import 'dart:convert';
import 'dart:typed_data';

import 'package:bytheway/core/map/geo_point.dart';
import 'package:bytheway/core/map/map_service.dart';
import 'package:bytheway/core/session/session_store.dart';
import 'package:bytheway/features/auth/domain/telegram_sign_in.dart';
import 'package:bytheway/features/driver/presentation/photo_picker.dart';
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

class FakeTelegramSignIn implements TelegramSignIn {
  String? idToken = 'telegram-token';

  @override
  Future<String?> requestIdToken() async => idToken;
}

class FakePhotoPicker implements PhotoPicker {
  FakePhotoPicker(this.path);

  final String path;

  @override
  Future<String?> pick({required bool fromCamera}) async => path;
}

/// Xarita o'rnida tugma: bosilsa, markaz [next] nuqtasiga suriladi.
class FakeMapService implements MapService {
  GeoPoint next = const GeoPoint(lat: 0, lon: 0);
  GeoPoint? openedAt;

  @override
  Widget centerPicker({
    required GeoPoint initial,
    required ValueChanged<GeoPoint> onCenterChanged,
  }) {
    openedAt = initial;
    return Align(
      alignment: Alignment.topCenter,
      child: TextButton(
        onPressed: () => onCenterChanged(next),
        child: const Text('xaritani surish'),
      ),
    );
  }
}

typedef Reply = (int status, Object body);

/// Backend o'rnini bosadi: haqiqiy Dio ishlaydi, faqat tarmoq soxta.
class FakeBackend implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final _replies = <String, Reply Function(RequestOptions)>{};
  bool offline = false;

  void on(String method, String path, Reply Function(RequestOptions) reply) =>
      _replies['$method $path'] = reply;

  void onPage(String path, List<Map<String, Object?>> items) => on(
    'GET',
    '$path?size=50',
    (_) =>
        (200, {'items': items, 'page': 0, 'size': 50, 'total': items.length}),
  );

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
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> sessionJson(int number) => {
  'accessToken': 'access-$number',
  'refreshToken': 'refresh-$number',
};

Map<String, Object?> profileJson({
  String name = 'Ali',
  String language = 'UZ',
}) => {
  'id': '1',
  'name': name,
  'phone': '+998901234567',
  'language': language,
  'photoUrl': null,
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
}) => {
  'id': id,
  'status': status,
  'departAt': '2027-01-10T04:30:00Z',
  'partySize': 2,
  'pricePerPerson': 10000,
};

Map<String, Object?> tripJson({String status = 'PLANNED'}) => {
  'id': 't1',
  'status': status,
  'departAt': '2027-01-10T04:30:00Z',
  'seats': 3,
  'radiusKm': 1.5,
  'pricePerPerson': 15000,
  'distanceMeters': 9000,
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
