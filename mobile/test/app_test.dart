import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

void main() {
  late AppHarness app;

  setUp(() => app = AppHarness());

  testWidgets('signs in with a code from the bot and signs out', (
    tester,
  ) async {
    await app.open(tester);
    await requestCode(tester);
    expect(app.backend.sentTo(loginPath), {'phone': '+998901234567'});

    await tapText(tester, 'Telegram botni ochish');
    expect(app.openedLinks.single.host, 't.me');

    await enterCode(tester);
    expect(app.backend.sentTo(confirmLoginPath), {
      'code': '123456',
      'language': 'UZ',
    });
    await tapText(tester, 'Profil');
    expect(find.text('+998 90 123 45 67'), findsOneWidget);
    expect(app.store.token, 'refresh-1');

    await tester.tap(find.byTooltip('Chiqish'));
    await tester.pumpAndSettle();

    expect(find.text('Kod olish'), findsOneWidget);
    expect(app.store.token, isNull);
  });

  testWidgets('known phone gets the code without opening the bot', (
    tester,
  ) async {
    app.backend.on(
      'POST',
      loginPath,
      (_) => (201, startedLoginJson(codeSent: true)),
    );
    await app.open(tester);
    await requestCode(tester);

    expect(find.textContaining('kod yubordi'), findsOneWidget);
    expect(find.text('Kod kelmadi, botni ochish'), findsOneWidget);
  });

  testWidgets('rejects incomplete phone and code', (tester) async {
    await app.open(tester);
    await tester.enterText(find.byType(TextFormField), '90 123');
    await tapText(tester, 'Kod olish');
    expect(find.text("Raqamni to'liq yozing"), findsOneWidget);
    expect(app.backend.count(loginPath), 0);

    await requestCode(tester);
    await tester.enterText(find.byType(TextFormField), '123');
    await tapText(tester, 'Kirish');
    expect(find.text('6 ta raqam yozing'), findsOneWidget);
    expect(app.backend.count(confirmLoginPath), 0);
  });

  testWidgets('wrong code can be corrected', (tester) async {
    app.backend.on(
      'POST',
      confirmLoginPath,
      (_) => (400, {'code': 'LOGIN_CODE_INVALID'}),
    );
    await app.open(tester);
    await signIn(tester);

    expect(find.text("Kod noto'g'ri"), findsOneWidget);
    expect(find.text('123456'), findsOneWidget);
  });

  testWidgets('expired request returns to the phone step', (tester) async {
    app.backend.on(
      'POST',
      confirmLoginPath,
      (_) => (409, {'code': 'LOGIN_REQUEST_EXPIRED'}),
    );
    await app.open(tester);
    await signIn(tester);

    expect(find.textContaining('Kod eskirgan'), findsOneWidget);
    expect(find.text('Kod olish'), findsOneWidget);
  });

  testWidgets('says when Telegram cannot be opened', (tester) async {
    app.canOpenLinks = false;
    await app.open(tester);
    await requestCode(tester);
    await tapText(tester, 'Telegram botni ochish');

    expect(find.text('Telegram ochilmadi'), findsOneWidget);
    await tapText(tester, "Raqamni o'zgartirish");
    expect(find.text('Kod olish'), findsOneWidget);
  });

  testWidgets('offers retry when profile cannot be loaded', (tester) async {
    app.store.token = 'refresh-1';
    app.backend.offline = true;
    await app.open(tester);
    await tapText(tester, 'Profil');
    expect(find.text("Internet aloqasi yo'q"), findsOneWidget);

    app.backend.offline = false;
    await tapText(tester, 'Qayta urinish');

    expect(find.text('+998 90 123 45 67'), findsOneWidget);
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
    await tapText(tester, "O'zgartirish");
    await tapText(tester, "O'zbekcha");
    await tapText(tester, 'Русский');
    await tapText(tester, 'Saqlash');

    expect(find.widgetWithText(AppBar, 'Профиль'), findsOneWidget);
    final sent = app.backend.requests.lastWhere((r) => r.method == 'PUT');
    expect(sent.data, {
      'firstName': 'Ali',
      'lastName': 'Valiyev',
      'birthDate': '1998-03-15',
      'language': 'RU',
    });
  });

  testWidgets('submits driver application', (tester) async {
    app.store.token = 'refresh-1';
    app.backend.on(
      'POST',
      verificationPath,
      (_) => (201, verificationJson('PENDING')),
    );
    await app.open(tester);
    await becomeDriver(tester);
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
    await becomeDriver(tester);
    await tapText(tester, 'Ariza rad etildi\nCobalt · 01A123BC');

    expect(find.text('Ariza rad etildi'), findsOneWidget);
    expect(find.text('Sababi: Rasm xira'), findsOneWidget);
    expect(find.widgetWithText(TextFormField, 'Cobalt'), findsOneWidget);
    expect(find.text('Yuborish'), findsOneWidget);
  });
}
