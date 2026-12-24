import 'package:bytheway/core/language/app_language.dart';
import 'package:bytheway/core/preferences/preference_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

const _mePath = '/api/v1/me';

void main() {
  late AppHarness app;

  setUp(() {
    app = AppHarness();
    app.backend
      ..on(
        'GET',
        _mePath,
        (_) => (200, profileJson(lastName: null, birthDate: null)),
      )
      ..on('PUT', _mePath, (_) => (200, profileJson()));
  });

  testWidgets('new person fills in details before using the app', (
    tester,
  ) async {
    await app.open(tester);
    await signIn(tester);

    expect(find.text("O'zingiz haqingizda"), findsOneWidget);
    expect(find.text('Ali'), findsNothing);
    await tapText(tester, 'Davom etish');
    expect(find.text("To'ldirilishi kerak"), findsNWidgets(3));
    expect(app.backend.count(_mePath), 1);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), ' Olim ');
    await tester.enterText(fields.at(1), 'Karimov');
    await tapText(tester, 'Sanani tanlang');
    await tapText(tester, '1998');
    await tapText(tester, '15');
    await tapText(tester, 'OK');
    await tapText(tester, 'Davom etish');

    final sent = app.backend.requests.lastWhere((r) => r.method == 'PUT');
    expect(sent.data, {
      'firstName': 'Olim',
      'lastName': 'Karimov',
      'birthDate': '1998-01-15',
      'language': 'UZ',
    });
    expect(find.text("O'zingiz haqingizda"), findsNothing);
    expect(find.text('Haydovchi topish'), findsOneWidget);
  });

  testWidgets('person who left before finishing is asked again', (
    tester,
  ) async {
    app.store.token = 'refresh-1';
    await app.open(tester);

    expect(find.text("O'zingiz haqingizda"), findsOneWidget);
    await tapText(tester, 'Chiqish');
    expect(find.text('Kod olish'), findsOneWidget);
  });

  testWidgets('language chosen on the login screen is used and remembered', (
    tester,
  ) async {
    await app.open(tester);

    expect(find.text('Русский'), findsNothing);
    await tapText(tester, "O'zbekcha");
    await tester.tap(find.byType(CheckedPopupMenuItem<AppLanguage>).last);
    await tester.pumpAndSettle();

    expect(find.text('Получить код'), findsOneWidget);
    expect(app.preferences.values[Preference.language], 'RU');
    await tester.enterText(find.byType(TextFormField), '901234567');
    await tapText(tester, 'Получить код');
    await tester.enterText(find.byType(TextFormField), '123456');
    await tapText(tester, 'Войти');
    expect(app.backend.sentTo(confirmLoginPath), {
      'code': '123456',
      'language': 'RU',
    });
  });

  testWidgets('country code is always visible and digits are grouped', (
    tester,
  ) async {
    await app.open(tester);
    expect(find.text('+998'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '901234567');

    expect(find.text('+998'), findsOneWidget);
    expect(find.text('90 123 45 67'), findsWidgets);
  });
}
