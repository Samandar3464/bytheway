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
    await openDriverHome(tester);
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
    expect(app.backend.count('$rideRequestsPath/r1/cancel'), 0);
    await tapText(tester, 'Ha, bekor qilish');

    expect(find.textContaining('Bekor qilingan'), findsOneWidget);
    expect(find.text('Bekor qilish'), findsNothing);
  });

  testWidgets('passenger extends a hidden request', (tester) async {
    Object? sent;
    app.backend
      ..onPage(rideRequestsPath, [rideRequestJson(status: 'EXPIRED')])
      ..on('POST', '$rideRequestsPath/r1/extend', (request) {
        sent = request.data;
        app.backend.onPage(rideRequestsPath, [rideRequestJson()]);
        return (200, rideRequestJson());
      });
    await app.open(tester);
    expect(find.textContaining("ko'rinmayapti"), findsOneWidget);

    await tapText(tester, 'Uzaytirish');
    await tapText(tester, '30 daqiqa');

    expect(sent, {'minutes': 30});
    expect(find.textContaining('09:40 gacha'), findsOneWidget);
  });

  testWidgets('driver cancels a trip only after confirmation', (tester) async {
    app.backend
      ..on('GET', verificationPath, (_) => (200, verificationJson('APPROVED')))
      ..onPage(tripsPath, [tripJson()])
      ..on('POST', '$tripsPath/t1/cancel', (_) {
        app.backend.onPage(tripsPath, [tripJson(status: 'CANCELLED')]);
        return (200, tripJson(status: 'CANCELLED'));
      });
    await app.open(tester);
    await openDriverHome(tester);

    await tapText(tester, 'Bekor qilish');
    expect(find.textContaining('kelishuvi ham bekor'), findsOneWidget);
    await tapText(tester, 'Orqaga');
    expect(app.backend.count('$tripsPath/t1/cancel'), 0);

    await tapText(tester, 'Bekor qilish');
    await tapText(tester, 'Ha, bekor qilish');
    expect(app.backend.count('$tripsPath/t1/cancel'), 1);
    expect(find.text('Bekor qilingan'), findsOneWidget);
  });

  testWidgets('passenger sees own route on the card and on the map', (
    tester,
  ) async {
    app.backend.onPage(rideRequestsPath, [rideRequestJson(status: 'MATCHED')]);
    await app.open(tester);

    expect(find.text("41.3-ko'cha"), findsOneWidget);
    expect(find.text("41.33-ko'cha"), findsOneWidget);
    expect(find.text("Joyni o'zgartirish"), findsNothing);

    await tapText(tester, "Xaritada ko'rish");
    expect(app.map.shownRide, (_home, _work));
    expect(find.textContaining('OpenStreetMap'), findsOneWidget);
    expect(find.text("41.3-ko'cha"), findsOneWidget);
  });

  testWidgets('passenger moves request nobody has accepted', (tester) async {
    const newHome = GeoPoint(lat: 41.35, lon: 69.21);
    app.backend
      ..onPage(rideRequestsPath, [rideRequestJson()])
      ..on('PUT', '$rideRequestsPath/r1/route', (_) {
        app.backend.onPage(rideRequestsPath, [
          rideRequestJson(pickupLat: newHome.lat),
        ]);
        return (200, rideRequestJson(pickupLat: newHome.lat));
      });
    await app.open(tester);
    await tapText(tester, "Joyni o'zgartirish");
    await choosePoint(tester, "41.3-ko'cha", newHome);
    await tapText(tester, 'Saqlash');

    expect(app.backend.requests.where((r) => r.method == 'PUT').single.data, {
      'pickup': {'lat': 41.35, 'lon': 69.21},
      'dropoff': {'lat': 41.33, 'lon': 69.28},
    });
    expect(find.text("41.35-ko'cha"), findsOneWidget);
    expect(find.text('Bekor qilish'), findsOneWidget);
  });

  testWidgets('keeps the new place when a driver has just accepted', (
    tester,
  ) async {
    app.backend
      ..onPage(rideRequestsPath, [rideRequestJson()])
      ..on(
        'PUT',
        '$rideRequestsPath/r1/route',
        (_) => (409, {'code': 'RIDE_REQUEST_CLOSED'}),
      );
    await app.open(tester);
    await tapText(tester, "Joyni o'zgartirish");
    await tapText(tester, 'Saqlash');

    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.text('Saqlash'), findsOneWidget);
  });

  testWidgets('unapproved driver is sent to the application', (tester) async {
    await app.open(tester);
    await openDriverHome(tester);

    expect(find.text("Safar e'lon qilish"), findsNothing);
    await tapText(tester, 'Haydovchi arizasi');
    expect(find.text('Mashina modeli'), findsOneWidget);
  });

  testWidgets('driver sees own route on the card and on the map', (
    tester,
  ) async {
    app.backend
      ..on('GET', verificationPath, (_) => (200, verificationJson('APPROVED')))
      ..onPage(tripsPath, [tripJson()]);
    await app.open(tester);
    await openDriverHome(tester);

    expect(find.text("41.3-ko'cha"), findsOneWidget);
    expect(find.text("41.33-ko'cha"), findsOneWidget);

    await tapText(tester, "Xaritada ko'rish");
    expect(app.map.shownRide, (_home, _work));
  });

  testWidgets('driver publishes trip from a saved route', (tester) async {
    app.backend
      ..onPage(savedRoutesPath, [savedRouteJson()])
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

  testWidgets('radius follows the limits set by administrator', (tester) async {
    app.backend
      ..on('GET', driverRadiusPath, (_) => (200, radiusLimitsJson(maxKm: 1.5)))
      ..onPage(savedRoutesPath, [savedRouteJson()])
      ..on('POST', tripsPath, (_) => (201, tripJson()));
    await openTripForm(tester);
    expect(tester.widget<Slider>(find.byType(Slider)).max, 1.5);

    // Shablonda 2 km, chegara esa undan keyin 1,5 km ga tushirilgan.
    await tapText(tester, 'Ishga');
    await tapText(tester, "E'lon qilish");

    expect(app.backend.sentTo(tripsPath), containsPair('radiusKm', 1.5));
  });

  testWidgets('driver cannot publish until radius limits are loaded', (
    tester,
  ) async {
    app.backend.on(
      'GET',
      driverRadiusPath,
      (_) => (503, {'code': 'UNAVAILABLE'}),
    );
    await openTripForm(tester);
    final publish = find.widgetWithText(FilledButton, "E'lon qilish");
    expect(tester.widget<FilledButton>(publish).onPressed, isNull);

    app.backend.on('GET', driverRadiusPath, (_) => (200, radiusLimitsJson()));
    await tapText(tester, 'Qayta urinish');

    expect(tester.widget<FilledButton>(publish).onPressed, isNotNull);
  });

  testWidgets('driver publishes again from the templates list', (tester) async {
    app.backend
      ..onPage(savedRoutesPath, [savedRouteJson(seats: 8)])
      ..on('GET', verificationPath, (_) => (200, verificationJson('APPROVED')))
      ..on('POST', tripsPath, (_) {
        app.backend.onPage(tripsPath, [tripJson()]);
        return (201, tripJson());
      });
    await app.open(tester);
    await openDriverHome(tester);
    await tapText(tester, 'Shablonlar');
    await tapText(tester, "E'lon berish");
    await tapText(tester, "E'lon qilish");

    expect(find.textContaining('Rejalangan'), findsOneWidget);
    final sent = app.backend.sentTo(tripsPath);
    expect(sent, containsPair('end', {'lat': 41.33, 'lon': 69.28}));
    // Mashinada uchta o'rin bor.
    expect(sent, containsPair('seats', 3));
  });

  testWidgets('passenger searches again from a template', (tester) async {
    app.backend
      ..onPage(savedRequestsPath, [savedRequestJson()])
      ..on('POST', rideRequestsPath, (_) => (201, rideRequestJson()))
      ..onPage('$rideRequestsPath/r1/matches', []);
    await app.open(tester);
    await tapText(tester, 'Shablonlar');
    await tapText(tester, "E'lon berish");
    await tapText(tester, 'Qidirish');

    final sent = app.backend.sentTo(rideRequestsPath);
    expect(sent, containsPair('pickup', {'lat': 41.30, 'lon': 69.20}));
    expect(sent, containsPair('partySize', 2));
    expect(sent, containsPair('pricePerPerson', 9000));
  });

  testWidgets('passenger saves and deletes a template', (tester) async {
    app.backend
      ..on('POST', savedRequestsPath, (_) {
        app.backend.onPage(savedRequestsPath, [savedRequestJson()]);
        return (201, savedRequestJson());
      })
      ..on('DELETE', '$savedRequestsPath/s1', (_) {
        app.backend.onPage(savedRequestsPath, []);
        return (204, '');
      });
    await app.open(tester);
    await tapText(tester, 'Haydovchi topish');
    await choosePoint(tester, 'Qayerdan', _home);
    await choosePoint(tester, 'Qayerga', _work);
    await tester.enterText(find.byType(TextFormField), '9000');
    await tapText(tester, 'Shablon qilib saqlash');
    await tester.enterText(find.byType(TextField).last, 'Ishga');
    await tapText(tester, 'Saqlash');
    expect(
      app.backend.sentTo(savedRequestsPath),
      containsPair('name', 'Ishga'),
    );
    expect(find.widgetWithText(ActionChip, 'Ishga'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    await tapText(tester, 'Shablonlar');
    await tapText(tester, "O'chirish");
    await tester.tap(find.widgetWithText(FilledButton, "O'chirish"));
    await tester.pumpAndSettle();

    expect(find.text("Hali shablon yo'q"), findsOneWidget);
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
    expect(find.text("41.3-ko'cha"), findsOneWidget);
  });

  testWidgets('driver saves the route under a name', (tester) async {
    app.backend.on('POST', savedRoutesPath, (_) => (201, {}));
    await openTripForm(tester);
    await choosePoint(tester, 'Boshlanish nuqtasi', _home);
    await choosePoint(tester, 'Tugash nuqtasi', _work);
    await tester.enterText(find.byType(TextFormField), '15000');
    await tapText(tester, 'Shablon qilib saqlash');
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
