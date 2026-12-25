import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:bytheway/core/preferences/preference_store.dart';
import 'package:bytheway/core/live/live_channel.dart';
import 'package:bytheway/core/live/live_signal.dart';
import 'package:bytheway/core/location/location_source.dart';
import 'package:bytheway/core/map/geo_point.dart';
import 'package:bytheway/core/share/share_sheet.dart';
import 'package:bytheway/core/map/map_camera.dart';
import 'package:bytheway/core/map/map_service.dart';
import 'package:bytheway/core/push/push_channel.dart';
import 'package:bytheway/core/session/session_store.dart';
import 'package:bytheway/core/photo/photo_picker.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';

class FakeSessionStore implements SessionStore {
  FakeSessionStore([this.token]);

  String? token;

  @override
  Future<String?> readRefreshToken() async => token;

  @override
  Future<void> writeRefreshToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

class FakePreferenceStore implements PreferenceStore {
  final values = <Preference, String>{Preference.language: 'UZ'};

  @override
  Future<String?> read(Preference preference) async => values[preference];

  @override
  Future<void> write(Preference preference, String value) async =>
      values[preference] = value;
}

class FakePhotoPicker implements PhotoPicker {
  FakePhotoPicker(this.path);

  final String path;

  @override
  Future<String?> pick({
    required bool fromCamera,
    required double maxSide,
  }) async => path;
}

/// Xarita o'rnida tugma: bosilsa, markaz [next] nuqtasiga suriladi.
class FakeMapService implements MapService {
  GeoPoint next = const GeoPoint(lat: 0, lon: 0);
  GeoPoint? openedAt;
  MapCamera? camera;

  @override
  Widget centerPicker({
    required GeoPoint initial,
    required MapCamera camera,
    required ValueChanged<GeoPoint> onCenterChanged,
  }) {
    openedAt = initial;
    this.camera = camera;
    return Align(
      alignment: Alignment.bottomCenter,
      child: TextButton(
        onPressed: () => onCenterChanged(next),
        child: const Text('xaritani surish'),
      ),
    );
  }

  (GeoPoint, GeoPoint)? shownRide;

  @override
  Widget ridePoints({required GeoPoint pickup, required GeoPoint dropoff}) {
    shownRide = (pickup, dropoff);
    return const SizedBox.shrink();
  }
}

/// WebSocket o'rnida: test signalni o'zi yuboradi yoki ulanishni uzadi.
class FakeLiveChannel implements LiveChannel {
  final tokens = <String>[];
  final expiredTokens = <String>{};
  bool offline = false;
  StreamController<LiveSignal>? _open;

  bool get isConnected => _open?.hasListener ?? false;

  void send(LiveSignal signal) => _open!.add(signal);

  Future<void> drop() => _open!.close();

  @override
  Future<Stream<LiveSignal>> connect(String accessToken) async {
    tokens.add(accessToken);
    if (offline) throw const SocketException('offline');
    if (expiredTokens.contains(accessToken)) throw const LiveUnauthorized();
    return (_open = StreamController<LiveSignal>()).stream;
  }
}

class FakeShareSheet implements ShareSheet {
  final shared = <String>[];

  @override
  Future<void> shareText(String text) async => shared.add(text);
}

class FakeLocationSource implements LocationSource {
  bool allowed = true;

  /// Test joyni keyinroq beradi: qidiruv vaqt oladi.
  Completer<GeoPoint?>? search;
  StreamController<GeoPoint>? _open;

  bool get isWatching => _open?.hasListener ?? false;

  void move(GeoPoint point) => _open!.add(point);

  void fail() => _open!.addError(StateError('GPS off'));

  @override
  Future<bool> ensureAllowed() async => allowed;

  @override
  Future<bool> isAllowed() async => allowed;

  @override
  Future<GeoPoint?> current() async => search?.future;

  @override
  Stream<GeoPoint> watch({
    required String notificationTitle,
    required String notificationText,
  }) => (_open = StreamController<GeoPoint>()).stream;
}

const mapOpeningsPath = '/api/v1/map-openings';
const placeNamesPath = '/api/v1/place-names';

typedef Reply = (int status, Object body);

/// Firebase o'rnida: ro'yxatdan o'tish va bosilgan bildirishnomani test beradi.
class FakePushChannel implements PushChannel {
  bool offline = false;
  bool isActive = false;
  int stops = 0;
  LiveSignal? initial;
  void Function(LiveSignal signal)? _onOpened;

  void tap(LiveSignal signal) => _onOpened!(signal);

  @override
  Future<void> start({
    required void Function(String installationId) onRegistered,
    required void Function(LiveSignal signal) onOpened,
  }) async {
    if (offline) return;
    _onOpened = onOpened;
    isActive = true;
    if (initial case final signal?) onOpened(signal);
    onRegistered('phone-1');
  }

  @override
  Future<void> stop() async {
    stops++;
    isActive = false;
  }
}

/// Backend o'rnini bosadi: haqiqiy Dio ishlaydi, faqat tarmoq soxta.
class FakeBackend implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final _replies = <String, Reply Function(RequestOptions)>{
    'POST $mapOpeningsPath': (_) => (204, ''),
    // Har nuqtaning o'z nomi bor, test qaysi joy tanlanganini shundan biladi.
    'POST $placeNamesPath': (request) =>
        (200, {'name': '${(request.data as Map)['lat']}-ko\'cha'}),
    'GET /api/v1/offers?size=50&rideRequestId=r1': (_) => (200, {'items': []}),
    'GET /api/v1/offers?size=50&tripId=t1': (_) => (200, {'items': []}),
  };
  bool offline = false;

  /// Berilsa, javobda server soati ham keladi.
  DateTime? clock;

  void on(String method, String path, Reply Function(RequestOptions) reply) =>
      _replies['$method $path'] = reply;

  void onPage(
    String path,
    List<Map<String, Object?>> items, {
    int size = 50,
    String filter = '',
  }) => on(
    'GET',
    '$path?size=$size$filter',
    (_) =>
        (200, {'items': items, 'page': 0, 'size': size, 'total': items.length}),
  );

  /// Oxirgi yuborilgan so'rovning tanasi.
  Object? sentTo(String path) => requests
      .lastWhere((request) => request.method == 'POST' && request.path == path)
      .data;

  int count(String path) =>
      requests.where((request) => request.path == path).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final (status, body) = _replies['${options.method} ${options.path}']!(
      options,
    );
    if (body is Uint8List) return ResponseBody.fromBytes(body, status);
    return ResponseBody.fromString(
      status == 204 ? '' : jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
        if (clock case final clock?)
          HttpHeaders.dateHeader: [HttpDate.format(clock)],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> startedLoginJson({bool codeSent = false}) => {
  'id': 'l1',
  'botUrl': 'https://t.me/bytheway_bot?start=l1',
  'codeSent': codeSent,
  'expiresAt': '2027-01-10T04:30:00Z',
};

Map<String, Object?> sessionJson(int number) => {
  'accessToken': 'access-$number',
  'refreshToken': 'refresh-$number',
};

Map<String, Object?> profileJson({
  String firstName = 'Ali',
  String? lastName = 'Valiyev',
  String? birthDate = '1998-03-15',
  String language = 'UZ',
  String? photoId,
}) => {
  'id': '1',
  'firstName': firstName,
  'lastName': lastName,
  'birthDate': birthDate,
  'phone': '+998901234567',
  'language': language,
  'photoId': photoId,
  'role': 'USER',
};

Map<String, Object?> verificationJson(String status, {String? reason}) => {
  'id': '1',
  'status': status,
  'submittedAt': '2026-12-22T10:00:00Z',
  'rejectionReason': reason,
  'vehicle': {
    'model': 'Cobalt',
    'plate': '01A123BC',
    'color': 'Oq',
    'seats': 3,
  },
};

Map<String, Object?> rideRequestJson({
  String id = 'r1',
  String status = 'OPEN',
  double pickupLat = 41.30,
}) => {
  'id': id,
  'status': status,
  'pickup': {'lat': pickupLat, 'lon': 69.20},
  'dropoff': {'lat': 41.33, 'lon': 69.28},
  'departAt': '2027-01-10T04:30:00Z',
  'expiresAt': '2027-01-10T04:40:00Z',
  'partySize': 2,
  'pricePerPerson': 10000,
};

Map<String, Object?> tripJson({String status = 'PLANNED'}) => {
  'id': 't1',
  'status': status,
  'start': {'lat': 41.30, 'lon': 69.20},
  'end': {'lat': 41.33, 'lon': 69.28},
  'departAt': '2027-01-10T04:30:00Z',
  'seats': 3,
  'radiusKm': 1.5,
  'pricePerPerson': 15000,
  'distanceMeters': 9000,
};

Map<String, Object?> radiusLimitsJson({double maxKm = 10}) => {
  'minKm': 0.5,
  'maxKm': maxKm,
  'defaultKm': 1.0,
};

Map<String, Object?> savedRouteJson({int seats = 2}) => {
  'id': 's1',
  'name': 'Ishga',
  'start': {'lat': 41.30, 'lon': 69.20},
  'end': {'lat': 41.33, 'lon': 69.28},
  'radiusKm': 2.0,
  'seats': seats,
  'pricePerPerson': 12000,
};

Map<String, Object?> savedRequestJson() => {
  'id': 's1',
  'name': 'Ishga',
  'pickup': {'lat': 41.30, 'lon': 69.20},
  'dropoff': {'lat': 41.33, 'lon': 69.28},
  'partySize': 2,
  'pricePerPerson': 9000,
};

Map<String, Object?> matchJson() => {
  'tripId': 't1',
  'driverName': 'Vali',
  'vehicleModel': 'Cobalt',
  'vehicleColor': 'Oq',
  'pricePerPerson': 15000,
  'seats': 3,
  'pickupAt': '2027-01-10T04:35:00Z',
  'pickupDistanceMeters': 333,
  'dropoffDistanceMeters': 251,
};

Map<String, Object?> passengerJson({int? extraDistanceMeters = 1240}) => {
  'rideRequestId': 'r1',
  'passengerName': 'Olim',
  'pickup': {'lat': 41.30, 'lon': 69.22},
  'dropoff': {'lat': 41.30, 'lon': 69.27},
  'partySize': 2,
  'pricePerPerson': 9000,
  'pickupAt': '2027-01-10T04:35:00Z',
  'extraDistanceMeters': extraDistanceMeters,
};

Map<String, Object?> offerJson({
  String status = 'PENDING',
  bool proposedByMe = false,
  int price = 12000,
}) => {
  'id': 'o1',
  'tripId': 't1',
  'rideRequestId': 'r1',
  'status': status,
  'iAmDriver': false,
  'proposedByMe': proposedByMe,
  'counterpartName': 'Vali',
  'pricePerPerson': price,
  'partySize': 2,
  'pickup': {'lat': 41.30, 'lon': 69.22},
  'dropoff': {'lat': 41.30, 'lon': 69.27},
  'pickupAt': '2027-01-10T04:35:00Z',
  'expiresAt': '2027-01-10T04:10:00Z',
};

Map<String, Object?> bookingJson({
  String status = 'ACCEPTED',
  bool iAmDriver = false,
}) => {
  'id': 'b1',
  'status': status,
  'tripId': 't1',
  'iAmDriver': iAmDriver,
  'counterpartName': 'Vali',
  'counterpartPhone': status == 'CANCELLED' ? null : '+998907654321',
  'vehicle': {'model': 'Cobalt', 'color': 'Oq', 'plate': '01A123BC'},
  'pricePerPerson': 12000,
  'partySize': 2,
  'pickup': {'lat': 41.30, 'lon': 69.22},
  'dropoff': {'lat': 41.30, 'lon': 69.27},
  'pickupAt': '2027-01-10T04:35:00Z',
};

Map<String, Object?> driverPlaceJson({
  double lon = 69.20,
  bool onTheWay = false,
  String updatedAt = '2027-01-10T04:31:00Z',
}) => {
  'onTheWay': onTheWay,
  'location': {'lat': 41.31, 'lon': lon},
  'departAt': '2027-01-10T04:30:00Z',
  'updatedAt': onTheWay ? updatedAt : null,
};

Map<String, Object?> approachJson({
  String state = 'ON_THE_WAY',
  double carLon = 69.20,
  DateTime? updatedAt,
}) => {
  'state': state,
  'distanceMeters': state == 'NOT_STARTED' ? null : 2210,
  'minutes': state == 'NOT_STARTED' ? null : 5,
  'location': state == 'NOT_STARTED' ? null : {'lat': 41.30, 'lon': carLon},
  'updatedAt': state == 'NOT_STARTED'
      ? null
      : (updatedAt ?? DateTime.now()).toUtc().toIso8601String(),
};
