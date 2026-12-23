import 'package:bytheway/core/map/geo_point.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

const _home = GeoPoint(lat: 41.30, lon: 69.20);
const _work = GeoPoint(lat: 41.33, lon: 69.28);

void main() {
  late AppHarness app;

  setUp(() {
    app = AppHarness();
    app.store.token = 'refresh-1';
  });

  Future<void> choosePoint(
    WidgetTester tester,
    String field,
    GeoPoint point,
  ) async {
    app.map.next = point;
    await tapText(tester, field);
    await tapText(tester, 'xaritani surish');
    await tapText(tester, 'Shu joyni tanlash');
  }

  Future<void> openTripForm(WidgetTester tester) async {
    app.backend.on(
      'GET',
      verificationPath,
      (_) => (200, verificationJson('APPROVED')),
    );
    await app.open(tester);
    await tapText(tester, 'Haydovchi');
    await tapText(tester, "Safar e'lon qilish");
  }

  testWidgets('passenger opens request and sees matching drivers', (
    tester,
  ) async {
    app.backend
      ..on('POST', rideRequestsPath, (_) => (201, rideRequestJson()))
      ..onPage('$rideRequestsPath/r1/matches', [matchJson()]);
    await app.open(tester);
    await tapText(tester, 'Haydovchi topish');

    await tapText(tester, 'Qidirish');
    expect(find.text('Nuqtani tanlang'), findsNWidgets(2));
    expect(find.text("To'ldirilishi kerak"), findsOneWidget);

    await choosePoint(tester, 'Qayerdan', _home);
    await choosePoint(tester, 'Qayerga', _work);
    expect(app.map.openedAt, _home);
    await tester.enterText(find.byType(TextFormField), '10000');
    await tapText(tester, 'Qidirish');

    expect(find.textContaining('Vali'), findsOneWidget);
    expect(find.textContaining('chiqishda 333 m'), findsOneWidget);
    final sent =
        app.backend.requests
                .firstWhere(
                  (request) =>
                      request.method == 'POST' &&
                      request.path == rideRequestsPath,
                )
                .data
            as Map<String, Object?>;
    expect(sent, containsPair('pickup', {'lat': 41.30, 'lon': 69.20}));
    expect(sent, containsPair('dropoff', {'lat': 41.33, 'lon': 69.28}));
    expect(sent, containsPair('pricePerPerson', 10000));
    expect(sent['departAt'], endsWith('Z'));
  });

  testWidgets('says so when there is no matching driver', (tester) async {
    app.backend
      ..onPage(rideRequestsPath, [rideRequestJson()])
      ..onPage('$rideRequestsPath/r1/matches', []);
    await app.open(tester);
    await tester.tap(find.textContaining('Faol'));
    await tester.pumpAndSettle();

    expect(find.textContaining("Hozircha mos haydovchi yo'q"), findsOneWidget);
  });

  testWidgets('passenger cancels request', (tester) async {
    app.backend
      ..onPage(rideRequestsPath, [rideRequestJson()])
      ..on('POST', '$rideRequestsPath/r1/cancel', (_) {
        app.backend.onPage(rideRequestsPath, [
          rideRequestJson(status: 'CANCELLED'),
        ]);
        return (200, rideRequestJson(status: 'CANCELLED'));
      });
    await app.open(tester);
    await tapText(tester, 'Bekor qilish');

    expect(find.textContaining('Bekor qilingan'), findsOneWidget);
    expect(find.text('Bekor qilish'), findsNothing);
  });

  testWidgets('unapproved driver is sent to the application', (tester) async {
    await app.open(tester);
    await tapText(tester, 'Haydovchi');

    expect(find.text("Safar e'lon qilish"), findsNothing);
    await tapText(tester, 'Haydovchi arizasi');
    expect(find.text('Mashina modeli'), findsOneWidget);
  });

  testWidgets('driver publishes trip from a saved route', (tester) async {
    app.backend
      ..onPage(savedRoutesPath, [
        {
          'name': 'Ishga',
          'start': {'lat': 41.30, 'lon': 69.20},
          'end': {'lat': 41.33, 'lon': 69.28},
          'radiusKm': 2.0,
          'pricePerPerson': 12000,
        },
      ])
      ..on('POST', tripsPath, (_) {
        app.backend.onPage(tripsPath, [tripJson()]);
        return (201, tripJson());
      });
    await openTripForm(tester);
    await tapText(tester, 'Ishga');
    await tapText(tester, "E'lon qilish");

    expect(find.textContaining('Rejalangan'), findsOneWidget);
    final sent =
        app.backend.requests
                .firstWhere(
                  (request) =>
                      request.method == 'POST' && request.path == tripsPath,
                )
                .data
            as Map<String, Object?>;
    expect(sent, containsPair('radiusKm', 2.0));
    expect(sent, containsPair('pricePerPerson', 12000));
    expect(sent, containsPair('start', {'lat': 41.30, 'lon': 69.20}));
  });

  testWidgets('keeps the form when the route cannot be calculated', (
    tester,
  ) async {
    app.backend.on(
      'POST',
      tripsPath,
      (_) => (503, {'code': 'ROUTING_UNAVAILABLE'}),
    );
    await openTripForm(tester);
    await choosePoint(tester, 'Boshlanish nuqtasi', _home);
    await choosePoint(tester, 'Tugash nuqtasi', _work);
    await tester.enterText(find.byType(TextFormField), '15000');
    await tapText(tester, "E'lon qilish");

    expect(find.textContaining('vaqtincha ishlamayapti'), findsOneWidget);
    expect(find.text('41.3000, 69.2000'), findsOneWidget);
  });

  testWidgets('driver saves the route under a name', (tester) async {
    app.backend.on('POST', savedRoutesPath, (_) => (201, {}));
    await openTripForm(tester);
    await choosePoint(tester, 'Boshlanish nuqtasi', _home);
    await choosePoint(tester, 'Tugash nuqtasi', _work);
    await tester.enterText(find.byType(TextFormField), '15000');
    await tapText(tester, "Doimiy yo'nalish qilib saqlash");
    await tester.enterText(find.byType(TextField).last, ' Ishga ');
    await tapText(tester, 'Saqlash');

    expect(find.text('Saqlandi'), findsOneWidget);
    final sent = app.backend.requests
        .firstWhere(
          (request) =>
              request.method == 'POST' && request.path == savedRoutesPath,
        )
        .data;
    expect(sent, containsPair('name', 'Ishga'));
  });
}
