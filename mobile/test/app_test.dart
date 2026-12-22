import 'dart:io';

import 'package:bytheway/app/app.dart';
import 'package:bytheway/core/network/http_client.dart';
import 'package:bytheway/core/session/session_store.dart';
import 'package:bytheway/features/auth/data/sdk_telegram_sign_in.dart';
import 'package:bytheway/features/driver/presentation/photo_picker.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fakes.dart';

const _login = 'Telegram orqali kirish';
const _verificationPath = '/api/v1/driver/verification';

void main() {
  late FakeBackend backend;
  late FakeSessionStore store;
  late FakeTelegramSignIn telegram;
  late File photo;

  setUp(() {
    backend = FakeBackend()
      ..on('POST', '/api/v1/auth/telegram', (_) => (200, sessionJson(1)))
      ..on('POST', '/api/v1/auth/refresh', (_) => (200, sessionJson(2)))
      ..on('POST', '/api/v1/auth/logout', (_) => (204, {}))
      ..on('GET', '/api/v1/me', (_) => (200, profileJson()))
      ..on(
        'GET',
        _verificationPath,
        (_) => (404, {'code': 'VERIFICATION_NOT_FOUND'}),
      );
    store = FakeSessionStore();
    telegram = FakeTelegramSignIn();
    final directory = Directory.systemTemp.createTempSync();
    addTearDown(() => directory.deleteSync(recursive: true));
    photo = File('${directory.path}/photo.jpg')..writeAsBytesSync([1, 2, 3]);
  });

  Future<void> openApp(WidgetTester tester) async {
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
          telegramSignInProvider.overrideWithValue(telegram),
          photoPickerProvider.overrideWithValue(FakePhotoPicker(photo.path)),
          publicHttpClientProvider.overrideWithValue(
            Dio()..httpClientAdapter = backend,
          ),
        ],
        child: const ByTheWayApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  testWidgets('signs in with Telegram and signs out', (tester) async {
    await openApp(tester);
    await tapText(tester, _login);

    expect(find.text('+998901234567'), findsOneWidget);
    expect(store.token, 'refresh-1');

    await tester.tap(find.byTooltip('Chiqish'));
    await tester.pumpAndSettle();

    expect(find.text(_login), findsOneWidget);
    expect(store.token, isNull);
  });

  testWidgets('stays on login screen when user cancels', (tester) async {
    telegram.idToken = null;
    await openApp(tester);
    await tapText(tester, _login);

    expect(find.text(_login), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('asks to share phone number', (tester) async {
    backend.on(
      'POST',
      '/api/v1/auth/telegram',
      (_) => (400, {'code': 'PHONE_REQUIRED'}),
    );
    await openApp(tester);
    await tapText(tester, _login);

    expect(find.textContaining('rozilik bering'), findsOneWidget);
  });

  testWidgets('offers retry when profile cannot be loaded', (tester) async {
    store.token = 'refresh-1';
    backend.offline = true;
    await openApp(tester);
    expect(find.text("Internet aloqasi yo'q"), findsOneWidget);

    backend.offline = false;
    await tapText(tester, 'Qayta urinish');

    expect(find.text('+998901234567'), findsOneWidget);
  });

  testWidgets('saving Russian language translates the app', (tester) async {
    store.token = 'refresh-1';
    backend.on('PUT', '/api/v1/me', (_) => (200, profileJson(language: 'RU')));
    await openApp(tester);
    await tapText(tester, "O'zbekcha");
    await tapText(tester, 'Русский');
    await tapText(tester, 'Saqlash');

    expect(find.text('Профиль'), findsOneWidget);
    expect(backend.requests.last.data, {'name': 'Ali', 'language': 'RU'});
  });

  testWidgets('submits driver application', (tester) async {
    store.token = 'refresh-1';
    backend.on(
      'POST',
      _verificationPath,
      (_) => (201, verificationJson('PENDING')),
    );
    await openApp(tester);
    await tapText(tester, "Haydovchi bo'lish");

    await tapText(tester, 'Yuborish');
    expect(find.text('Rasm tanlang'), findsNWidgets(2));
    expect(find.text("To'ldirilishi kerak"), findsNWidgets(3));

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Cobalt');
    await tester.enterText(fields.at(1), '01 A 123 BC');
    await tester.enterText(fields.at(2), 'Oq');
    for (final document in ['Haydovchilik guvohnomasi', 'Texnik pasport']) {
      await tapText(tester, document);
      await tapText(tester, 'Suratga olish');
    }
    await tapText(tester, 'Yuborish');

    expect(find.text('Arizangiz tekshirilmoqda'), findsOneWidget);
    expect(find.text('Yuborish'), findsNothing);
    final form = backend.requests.last.data as FormData;
    expect(Map.fromEntries(form.fields), {
      'model': 'Cobalt',
      'plate': '01 A 123 BC',
      'color': 'Oq',
      'seats': '4',
    });
    expect(form.files.map((file) => file.key), [
      'driverLicense',
      'vehicleRegistration',
    ]);
  });

  testWidgets('rejected driver sees reason and filled form', (tester) async {
    store.token = 'refresh-1';
    backend.on(
      'GET',
      _verificationPath,
      (_) => (200, verificationJson('REJECTED', reason: 'Rasm xira')),
    );
    await openApp(tester);
    await tapText(tester, "Haydovchi bo'lish");

    expect(find.text('Ariza rad etildi: Rasm xira'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Cobalt'), findsOneWidget);
    expect(find.text('Yuborish'), findsOneWidget);
  });
}
