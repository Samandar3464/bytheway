import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

const _login = 'Telegram orqali kirish';

void main() {
  late AppHarness app;

  setUp(() => app = AppHarness());

  testWidgets('signs in with Telegram and signs out', (tester) async {
    await app.open(tester);
    await tapText(tester, _login);
    await tapText(tester, 'Profil');

    expect(find.text('+998901234567'), findsOneWidget);
    expect(app.store.token, 'refresh-1');

    await tester.tap(find.byTooltip('Chiqish'));
    await tester.pumpAndSettle();

    expect(find.text(_login), findsOneWidget);
    expect(app.store.token, isNull);
  });

  testWidgets('stays on login screen when user cancels', (tester) async {
    app.telegram.idToken = null;
    await app.open(tester);
    await tapText(tester, _login);

    expect(find.text(_login), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('asks to share phone number', (tester) async {
    app.backend.on(
      'POST',
      '/api/v1/auth/telegram',
      (_) => (400, {'code': 'PHONE_REQUIRED'}),
    );
    await app.open(tester);
    await tapText(tester, _login);

    expect(find.textContaining('rozilik bering'), findsOneWidget);
  });

  testWidgets('offers retry when profile cannot be loaded', (tester) async {
    app.store.token = 'refresh-1';
    app.backend.offline = true;
    await app.open(tester);
    await tapText(tester, 'Profil');
    expect(find.text("Internet aloqasi yo'q"), findsOneWidget);

    app.backend.offline = false;
    await tapText(tester, 'Qayta urinish');

    expect(find.text('+998901234567'), findsOneWidget);
  });

  testWidgets('saving Russian language translates the app', (tester) async {
    app.store.token = 'refresh-1';
    app.backend.on(
      'PUT',
      '/api/v1/me',
      (_) => (200, profileJson(language: 'RU')),
    );
    await app.open(tester);
    await tapText(tester, 'Profil');
    await tapText(tester, "O'zbekcha");
    await tapText(tester, 'Русский');
    await tapText(tester, 'Saqlash');

    expect(find.widgetWithText(AppBar, 'Профиль'), findsOneWidget);
    expect(app.backend.requests.last.data, {'name': 'Ali', 'language': 'RU'});
  });

  testWidgets('submits driver application', (tester) async {
    app.store.token = 'refresh-1';
    app.backend.on(
      'POST',
      verificationPath,
      (_) => (201, verificationJson('PENDING')),
    );
    await app.open(tester);
    await tapText(tester, 'Profil');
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
    final form = app.backend.requests.last.data as FormData;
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
    app.store.token = 'refresh-1';
    app.backend.on(
      'GET',
      verificationPath,
      (_) => (200, verificationJson('REJECTED', reason: 'Rasm xira')),
    );
    await app.open(tester);
    await tapText(tester, 'Profil');
    await tapText(tester, "Haydovchi bo'lish");

    expect(find.text('Ariza rad etildi: Rasm xira'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Cobalt'), findsOneWidget);
    expect(find.text('Yuborish'), findsOneWidget);
  });
}
