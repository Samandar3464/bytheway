import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

void main() {
  late AppHarness app;

  setUp(() => app = AppHarness()..store.token = 'refresh-1');

  void onRequestOffers(List<Map<String, Object?>> offers) =>
      app.backend.onPage(offersPath, offers, filter: '&rideRequestId=r1');

  Future<void> openRequest(WidgetTester tester) async {
    await app.open(tester);
    await tester.tap(find.textContaining('kishi').first);
    await tester.pumpAndSettle();
  }

  testWidgets('open request shows its offers and matching drivers', (
    tester,
  ) async {
    app.backend
      ..onPage(rideRequestsPath, [rideRequestJson()])
      ..onPage('$rideRequestsPath/r1/matches', [matchJson()]);
    onRequestOffers([
      offerJson(),
      {
        ...offerJson(status: 'REJECTED'),
        'id': 'o2',
        'counterpartName': 'Dilshod',
      },
    ]);
    await openRequest(tester);

    expect(find.text('Takliflar'), findsOneWidget);
    expect(find.text('Qabul qilish'), findsOneWidget);
    expect(find.text('Mos haydovchilar'), findsOneWidget);
    expect(find.text('Dilshod'), findsNothing);
  });

  testWidgets('accepting inside the request leaves only that offer', (
    tester,
  ) async {
    app.backend
      ..onPage(rideRequestsPath, [rideRequestJson()])
      ..onPage('$rideRequestsPath/r1/matches', [matchJson()])
      ..on('POST', '$offersPath/o1/accept', (_) {
        app.backend
          ..onPage(rideRequestsPath, [rideRequestJson(status: 'MATCHED')])
          ..onPage(bookingsPath, [bookingJson()]);
        onRequestOffers([
          offerJson(status: 'ACCEPTED'),
          {
            ...offerJson(status: 'CANCELLED'),
            'id': 'o2',
            'counterpartName': 'Dilshod',
          },
        ]);
        return (200, {'bookingId': 'b1'});
      });
    onRequestOffers([offerJson()]);
    await openRequest(tester);
    await tapText(tester, 'Qabul qilish');

    expect(find.text('Qabul qilingan'), findsOneWidget);
    expect(find.text('Mos haydovchilar'), findsNothing);
    expect(find.text('Dilshod'), findsNothing);

    await tapText(tester, 'Kelishilgan safarni ochish');
    expect(find.widgetWithText(AppBar, 'Kelishuv'), findsOneWidget);
    expect(find.text('Ulashish'), findsOneWidget);
  });
}
