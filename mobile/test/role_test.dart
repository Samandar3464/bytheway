import 'package:bytheway/core/live/live_signal.dart';
import 'package:bytheway/core/preferences/preference_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

void main() {
  late AppHarness app;

  setUp(() => app = AppHarness()..store.token = 'refresh-1');

  List<String> tabs(WidgetTester tester) => tester
      .widgetList<NavigationDestination>(find.byType(NavigationDestination))
      .map((tab) => tab.label)
      .toList();

  testWidgets('shows only sections of the chosen role', (tester) async {
    await app.open(tester);
    expect(tabs(tester), ["Yo'lovchi", 'Kelishuv', 'Profil']);

    await openDriverHome(tester);

    expect(tabs(tester), ['Haydovchi', 'Kelishuv', 'Profil']);
    expect(find.text('Haydovchi arizasi'), findsOneWidget);
    expect(app.preferences.values[Preference.role], 'driver');
  });

  testWidgets('driver returns to the driver home', (tester) async {
    app.preferences.values[Preference.role] = 'driver';
    await app.open(tester);

    expect(find.widgetWithText(AppBar, 'Safarlarim'), findsOneWidget);
  });

  testWidgets('next account starts as a passenger', (tester) async {
    app.preferences.values[Preference.role] = 'driver';
    await app.open(tester);
    await tapText(tester, 'Profil');
    await tester.tap(find.byTooltip('Chiqish'));
    await tester.pumpAndSettle();

    await signIn(tester);

    expect(tabs(tester).first, "Yo'lovchi");
  });

  testWidgets('notification for the other role switches to it', (tester) async {
    app.backend.on(
      'GET',
      verificationPath,
      (_) => (200, verificationJson('APPROVED')),
    );
    await app.open(tester);

    app.push.tap(LiveSignal.passengerFound);
    await tester.pumpAndSettle();

    expect(tabs(tester).first, 'Haydovchi');
    expect(find.widgetWithText(AppBar, 'Safarlarim'), findsOneWidget);
  });
}
