import 'package:bytheway/app/app.dart';
import 'package:bytheway/core/preferences/preference_store.dart';
import 'package:bytheway/core/link/external_link.dart';
import 'package:bytheway/core/live/live_channel.dart';
import 'package:bytheway/core/location/location_source.dart';
import 'package:bytheway/core/map/map_service.dart';
import 'package:bytheway/core/network/http_client.dart';
import 'package:bytheway/core/share/share_sheet.dart';
import 'package:bytheway/core/push/push_channel.dart';
import 'package:bytheway/core/session/session_store.dart';
import 'package:bytheway/core/photo/photo_picker.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fakes.dart';

const loginPath = '/api/v1/auth/login-requests';
const confirmLoginPath = '$loginPath/l1/confirm';
const verificationPath = '/api/v1/driver/verification';
const rideRequestsPath = '/api/v1/ride-requests';
const tripsPath = '/api/v1/trips';
const offersPath = '/api/v1/offers';
const bookingsPath = '/api/v1/bookings';
const givenRatingsPath = '/api/v1/ratings/given?bookingIds=b1';
const pushDevicesPath = '/api/v1/push-devices';
const driverRadiusPath = '/api/v1/driver-radius';
const savedRoutesPath = '/api/v1/saved-routes';
const savedRequestsPath = '/api/v1/saved-requests';

/// Butun ilovani soxta tarmoq, kamera va xarita bilan ochadi.
class AppHarness {
  final backend = FakeBackend()
    ..on('POST', loginPath, (_) => (201, startedLoginJson()))
    ..on('POST', confirmLoginPath, (_) => (200, sessionJson(1)))
    ..on('POST', '/api/v1/auth/refresh', (_) => (200, sessionJson(2)))
    ..on('POST', '/api/v1/auth/logout', (_) => (204, {}))
    ..on('POST', pushDevicesPath, (_) => (204, {}))
    ..on('GET', '/api/v1/me', (_) => (200, profileJson()))
    ..on(
      'GET',
      verificationPath,
      (_) => (404, {'code': 'VERIFICATION_NOT_FOUND'}),
    )
    ..onPage(rideRequestsPath, [])
    ..onPage(tripsPath, [])
    ..on('GET', driverRadiusPath, (_) => (200, radiusLimitsJson()))
    ..onPage(savedRoutesPath, [])
    ..onPage(savedRequestsPath, [])
    ..onPage(offersPath, [])
    ..onPage(bookingsPath, [])
    ..on('GET', givenRatingsPath, (_) => (200, {'items': []}))
    ..on('GET', '/api/v1/ratings/mine', (_) => (200, {'rating': null}))
    ..on(
      'GET',
      '$bookingsPath/b1/approach',
      (_) => (200, approachJson(state: 'NOT_STARTED')),
    );
  final store = FakeSessionStore();
  final preferences = FakePreferenceStore();
  final openedLinks = <Uri>[];
  bool canOpenLinks = true;
  final map = FakeMapService();
  final live = FakeLiveChannel();
  final share = FakeShareSheet();
  final push = FakePushChannel();
  final location = FakeLocationSource();

  Future<void> open(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2800);
    tester.view.devicePixelRatio = 2.5;
    tester.platformDispatcher.localesTestValue = const [Locale('uz')];
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(
      ProviderScope(
        retry: (_, _) => null,
        overrides: [
          sessionStoreProvider.overrideWithValue(store),
          preferenceStoreProvider.overrideWithValue(preferences),
          externalLinkProvider.overrideWithValue((link) async {
            openedLinks.add(link);
            return canOpenLinks;
          }),
          // Doimiy fayl: Windows ochiq turgan vaqtinchalik faylni o'chirtirmaydi.
          photoPickerProvider.overrideWithValue(
            FakePhotoPicker('test/support/photo.jpg'),
          ),
          mapServiceProvider.overrideWithValue(map),
          liveChannelProvider.overrideWithValue(live),
          shareSheetProvider.overrideWithValue(share),
          pushChannelProvider.overrideWithValue(push),
          locationSourceProvider.overrideWithValue(location),
          publicHttpClientProvider.overrideWithValue(
            Dio()..httpClientAdapter = backend,
          ),
        ],
        child: const ByTheWayApp(),
      ),
    );
    await tester.pumpAndSettle();
  }
}

Future<void> signIn(WidgetTester tester) async {
  await requestCode(tester);
  await enterCode(tester);
}

Future<void> requestCode(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField), '90 123 45 67');
  await tapText(tester, 'Kod olish');
}

Future<void> enterCode(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField), '123456');
  await tapText(tester, 'Kirish');
}

Future<void> tapText(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

Future<void> becomeDriver(WidgetTester tester) async {
  await tapText(tester, 'Profil');
  await tapText(tester, 'Haydovchi');
}

/// Haydovchi rolini tanlab, uning bosh sahifasini ochadi.
Future<void> openDriverHome(WidgetTester tester) async {
  await becomeDriver(tester);
  await tester.tap(
    find.descendant(
      of: find.byType(NavigationBar),
      matching: find.text('Haydovchi'),
    ),
  );
  await tester.pumpAndSettle();
}
