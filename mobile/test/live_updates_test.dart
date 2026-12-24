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

  testWidgets('new offer appears by itself', (tester) async {
    await app.open(tester);
    app.backend.onPage(offersPath, [offerJson()]);

    app.live.send(LiveSignal.offerReceived);
    await tester.pumpAndSettle();
    expect(find.text('Yangi narx taklifi keldi'), findsOneWidget);
    await tapText(tester, "Ko'rish");

    expect(find.text('Qabul qilish'), findsOneWidget);
  });

  testWidgets('closed offer refreshes the open list without a message', (
    tester,
  ) async {
    app.backend.onPage(offersPath, [offerJson()]);
    await app.open(tester);
    await tapText(tester, 'Kelishuv');
    app.backend.onPage(offersPath, [offerJson(status: 'CANCELLED')]);

    app.live.send(LiveSignal.offerClosed);
    await tester.pumpAndSettle();

    expect(find.textContaining('Bekor qilingan'), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('approved application changes the open profile by itself', (
    tester,
  ) async {
    app.backend.on(
      'GET',
      verificationPath,
      (_) => (200, verificationJson('PENDING')),
    );
    await app.open(tester);
    await becomeDriver(tester);
    expect(find.textContaining('Arizangiz tekshirilmoqda'), findsOneWidget);
    app.backend.on(
      'GET',
      verificationPath,
      (_) => (200, verificationJson('APPROVED')),
    );

    app.live.send(LiveSignal.driverReviewed);
    await tester.pumpAndSettle();

    expect(find.textContaining('Arizangiz tekshirilmoqda'), findsNothing);
    expect(find.text('Cobalt · 01A123BC'), findsOneWidget);
  });

  testWidgets('revoked driver sees the reason', (tester) async {
    app.backend.on(
      'GET',
      verificationPath,
      (_) => (200, verificationJson('APPROVED')),
    );
    await app.open(tester);
    app.backend.on(
      'GET',
      verificationPath,
      (_) => (
        200,
        {
          ...verificationJson('REJECTED'),
          'rejectionReason': 'Mashina sotilgan',
        },
      ),
    );

    app.live.send(LiveSignal.driverRevoked);
    await tester.pumpAndSettle();
    expect(find.text("Haydovchilik ruxsatingiz to'xtatildi"), findsOneWidget);
    await tapText(tester, "Ko'rish");

    expect(find.textContaining('Mashina sotilgan'), findsOneWidget);
  });

  testWidgets('says that an administrator closed the listing', (tester) async {
    await app.open(tester);

    app.live.send(LiveSignal.tripCancelled);
    await tester.pumpAndSettle();
    expect(find.text('Safaringizni administrator bekor qildi'), findsOneWidget);

    app.live.send(LiveSignal.rideRequestCancelled);
    await tester.pumpAndSettle();
    expect(find.text("E'loningizni administrator yopdi"), findsOneWidget);
  });

  testWidgets('reconnects and catches up after the connection drops', (
    tester,
  ) async {
    await app.open(tester);
    await tapText(tester, 'Kelishuv');
    app.live.offline = true;
    await app.live.drop();
    await tester.pump(const Duration(seconds: 1));
    expect(app.live.isConnected, isFalse);

    app.live.offline = false;
    app.backend.onPage(offersPath, [offerJson()]);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(app.live.isConnected, isTrue);
    expect(find.text('Qabul qilish'), findsOneWidget);
  });

  testWidgets('renews an expired token before connecting', (tester) async {
    app.live.expiredTokens.add('access-1');
    app.store.token = null;
    await app.open(tester);
    await signIn(tester);

    expect(app.live.tokens, ['access-1', 'access-2']);
    expect(app.live.isConnected, isTrue);
  });

  testWidgets('disconnects on logout and while in background', (tester) async {
    await app.open(tester);
    expect(app.live.isConnected, isTrue);

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(app.live.isConnected, isFalse);
    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(app.live.isConnected, isTrue);

    await tapText(tester, 'Profil');
    await tester.tap(find.byTooltip('Chiqish'));
    await tester.pumpAndSettle();
    expect(app.live.isConnected, isFalse);
  });
}
