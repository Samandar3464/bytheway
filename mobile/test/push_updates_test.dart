import 'package:bytheway/core/live/live_signal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

void main() {
  late AppHarness app;

  setUp(() {
    app = AppHarness();
    app.store.token = 'refresh-1';
  });

  void returnToApp(WidgetTester tester) {
    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
  }

  testWidgets('registers the phone of a signed-in user', (tester) async {
    await app.open(tester);

    expect(app.backend.sentTo(pushDevicesPath), {'installationId': 'phone-1'});
    expect(app.push.stops, 0);
  });

  testWidgets('registers only after sign-in', (tester) async {
    app.store.token = null;
    await app.open(tester);
    expect(app.backend.count(pushDevicesPath), 0);

    await signIn(tester);

    expect(app.backend.count(pushDevicesPath), 1);
  });

  testWidgets('stops pushes on logout', (tester) async {
    await app.open(tester);
    await tapText(tester, 'Profil');
    await tester.tap(find.byTooltip('Chiqish'));
    await tester.pumpAndSettle();

    expect(app.push.isActive, isFalse);
  });

  testWidgets('retries when the app returns after a failed attempt', (
    tester,
  ) async {
    app.push.offline = true;
    await app.open(tester);
    expect(app.backend.count(pushDevicesPath), 0);

    app.push.offline = false;
    returnToApp(tester);
    await tester.pumpAndSettle();
    returnToApp(tester);
    await tester.pumpAndSettle();

    expect(app.backend.count(pushDevicesPath), 1);
  });

  testWidgets('tapped notification opens its section', (tester) async {
    app.backend.onPage(offersPath, [offerJson()]);
    await app.open(tester);
    expect(find.text('Qabul qilish'), findsNothing);

    app.push.tap(LiveSignal.offerReceived);
    await tester.pumpAndSettle();

    expect(find.text('Qabul qilish'), findsOneWidget);
  });

  testWidgets('notification that launched the app opens its section', (
    tester,
  ) async {
    app.push.initial = LiveSignal.offerReceived;
    app.backend.onPage(offersPath, [offerJson()]);

    await app.open(tester);

    expect(find.text('Qabul qilish'), findsOneWidget);
  });

  testWidgets('offer notification opens the offers tab', (tester) async {
    app.backend.onPage(offersPath, [offerJson()]);
    await app.open(tester);
    await tapText(tester, 'Kelishuv');
    await tapText(tester, 'Kelishilgan');
    await tapText(tester, 'Profil');
    expect(find.text('Qabul qilish'), findsNothing);

    app.push.tap(LiveSignal.offerReceived);
    await tester.pumpAndSettle();

    expect(find.text('Qabul qilish'), findsOneWidget);
  });

  testWidgets('agreement notification opens the agreements tab every time', (
    tester,
  ) async {
    app.backend.onPage(offersPath, [offerJson()]);
    await app.open(tester);

    app.push.tap(LiveSignal.offerAccepted);
    await tester.pumpAndSettle();
    expect(find.text('Qabul qilish'), findsNothing);

    await tapText(tester, 'Takliflar');
    expect(find.text('Qabul qilish'), findsOneWidget);
    app.push.tap(LiveSignal.driverDeparted);
    await tester.pumpAndSettle();

    expect(find.text('Qabul qilish'), findsNothing);
  });
}
