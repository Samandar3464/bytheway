import 'package:bytheway/core/map/geo_point.dart';
import 'package:bytheway/core/map/live_car_map.dart';
import 'package:bytheway/core/map/navigator_link.dart';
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

  Future<void> openOffers(WidgetTester tester) async {
    await app.open(tester);
    await tapText(tester, 'Kelishuv');
  }

  testWidgets('passenger offers own price to a matching driver', (
    tester,
  ) async {
    app.backend
      ..onPage(rideRequestsPath, [rideRequestJson()])
      ..onPage('$rideRequestsPath/r1/matches', [matchJson()])
      ..on('POST', offersPath, (_) => (201, {'id': 'o1'}));
    await app.open(tester);
    await tester.tap(find.textContaining('Faol'));
    await tester.pumpAndSettle();
    await tapText(tester, "So'rov yuborish");

    expect(find.text('15000'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), '11000');
    await tapText(tester, 'Yuborish');

    expect(find.text('Taklif yuborildi'), findsOneWidget);
    expect(app.backend.sentTo(offersPath), {
      'tripId': 't1',
      'rideRequestId': 'r1',
      'pricePerPerson': 11000,
    });
  });

  testWidgets('driver sees passengers and agrees to the listed price', (
    tester,
  ) async {
    app.backend
      ..on('GET', verificationPath, (_) => (200, verificationJson('APPROVED')))
      ..onPage(tripsPath, [tripJson()])
      ..onPage('$tripsPath/t1/matches', [passengerJson()], size: 20)
      ..on('POST', offersPath, (_) => (201, {'id': 'o1'}));
    await app.open(tester);
    await openDriverHome(tester);
    await tester.tap(find.textContaining('Rejalangan'));
    await tester.pumpAndSettle();
    await tapText(tester, "Yo'lingizdagi yo'lovchilar");

    expect(find.textContaining("Qo'shimcha yo'l: 1,2 km"), findsOneWidget);
    await tapText(tester, "So'rov yuborish");
    await tapText(tester, 'Yuborish');

    expect(
      app.backend.sentTo(offersPath),
      containsPair('pricePerPerson', 9000),
    );
  });

  testWidgets('driver sees where the passenger gets in and out', (
    tester,
  ) async {
    app.backend
      ..on('GET', verificationPath, (_) => (200, verificationJson('APPROVED')))
      ..onPage(tripsPath, [tripJson()])
      ..onPage('$tripsPath/t1/matches', [passengerJson()], size: 20)
      ..on('POST', offersPath, (_) => (201, {'id': 'o1'}));
    await app.open(tester);
    await openDriverHome(tester);
    await tester.tap(find.textContaining('Rejalangan'));
    await tester.pumpAndSettle();
    await tapText(tester, "Yo'lingizdagi yo'lovchilar");
    await tapText(tester, "Xaritada ko'rish");

    const pickup = GeoPoint(lat: 41.30, lon: 69.22);
    const dropoff = GeoPoint(lat: 41.30, lon: 69.27);
    expect(app.map.shownRide, (pickup, dropoff));
    await tapText(tester, 'Xaritalarda ochish');
    expect(app.openedLinks, [yandexMapsRouteLink(pickup, dropoff)]);

    await tapText(tester, "So'rov yuborish");
    await tapText(tester, 'Yuborish');
    expect(
      app.backend.sentTo(offersPath),
      containsPair('pricePerPerson', 9000),
    );
  });

  testWidgets('passenger sees where a matching driver starts', (tester) async {
    app.backend
      ..onPage(rideRequestsPath, [rideRequestJson()])
      ..onPage('$rideRequestsPath/r1/matches', [matchJson()])
      ..on(
        'GET',
        '$rideRequestsPath/r1/matches/t1/driver-place',
        (_) => (
          200,
          {
            'driver': driverPlaceJson(),
            'pickup': {'lat': 41.30, 'lon': 69.22},
          },
        ),
      )
      ..on('POST', offersPath, (_) => (201, {'id': 'o1'}));
    await app.open(tester);
    await tester.tap(find.textContaining('Faol'));
    await tester.pumpAndSettle();
    await tapText(tester, "Xaritada ko'rish");

    final map = tester.widget<LiveCarMap>(find.byType(LiveCarMap));
    expect(map.car, const GeoPoint(lat: 41.31, lon: 69.20));
    expect(map.pickup, const GeoPoint(lat: 41.30, lon: 69.22));
    expect(find.text("41.31-ko'cha"), findsOneWidget);
    expect(find.textContaining("yo'lga chiqadi"), findsOneWidget);

    await tapText(tester, "So'rov yuborish");
    await tapText(tester, 'Yuborish');
    expect(app.backend.sentTo(offersPath), containsPair('tripId', 't1'));
  });

  testWidgets('closes an offer on the open page when its time runs out', (
    tester,
  ) async {
    final expiresAt = DateTime.now().add(const Duration(minutes: 2));
    Map<String, Object?> offer(String status) => {
      ...offerJson(status: status),
      'expiresAt': expiresAt.toUtc().toIso8601String(),
    };
    app.backend.onPage(offersPath, [offer('PENDING')]);
    await openOffers(tester);
    expect(find.text('Qabul qilish'), findsOneWidget);

    app.backend.onPage(offersPath, [offer('EXPIRED')]);
    await tester.pump(const Duration(minutes: 2, seconds: 5));
    await tester.pumpAndSettle();

    expect(find.text('Qabul qilish'), findsNothing);
    expect(find.text('Muddati tugagan'), findsOneWidget);
  });

  testWidgets('follows the driver of an offer only while it is open', (
    tester,
  ) async {
    void driverAt(double lon) => app.backend.on(
      'GET',
      '$offersPath/o1/driver-place',
      (_) => (200, driverPlaceJson(lon: lon, onTheWay: true)),
    );
    double car() => tester.widget<LiveCarMap>(find.byType(LiveCarMap)).car.lon;
    app.backend.onPage(offersPath, [offerJson()]);
    driverAt(69.20);
    await openOffers(tester);
    await tapText(tester, "Xaritada ko'rish");
    expect(car(), 69.20);
    expect(find.textContaining('hozir shu yerda'), findsOneWidget);
    expect(find.text("So'rov yuborish"), findsNothing);

    driverAt(69.21);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(car(), 69.21);

    app.backend.on(
      'GET',
      '$offersPath/o1/driver-place',
      (_) => (
        200,
        driverPlaceJson(onTheWay: true, updatedAt: '2026-01-10T04:31:00Z'),
      ),
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.textContaining('hozir shu yerda'), findsNothing);
    expect(find.textContaining('aloqa uzilgan'), findsOneWidget);

    app.backend.on(
      'GET',
      '$offersPath/o1/driver-place',
      (_) => (409, {'code': 'OFFER_CLOSED'}),
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.byType(LiveCarMap), findsNothing);
  });

  testWidgets('driver sees the passenger of a received offer on the map', (
    tester,
  ) async {
    app.backend.onPage(offersPath, [
      {...offerJson(), 'iAmDriver': true},
    ]);
    await openOffers(tester);
    await tapText(tester, "Xaritada ko'rish");

    expect(app.map.shownRide, (
      const GeoPoint(lat: 41.30, lon: 69.22),
      const GeoPoint(lat: 41.30, lon: 69.27),
    ));
    expect(find.text("So'rov yuborish"), findsNothing);
  });

  testWidgets('shows passenger even when extra distance is unknown', (
    tester,
  ) async {
    app.backend
      ..on('GET', verificationPath, (_) => (200, verificationJson('APPROVED')))
      ..onPage(tripsPath, [tripJson()])
      ..onPage('$tripsPath/t1/matches', [
        passengerJson(extraDistanceMeters: null),
      ], size: 20);
    await app.open(tester);
    await openDriverHome(tester);
    await tester.tap(find.textContaining('Rejalangan'));
    await tester.pumpAndSettle();
    await tapText(tester, "Yo'lingizdagi yo'lovchilar");

    expect(find.textContaining("noma'lum"), findsOneWidget);
  });

  testWidgets('accepting an offer opens the booking with the phone', (
    tester,
  ) async {
    app.backend
      ..onPage(offersPath, [offerJson()])
      ..on('POST', '$offersPath/o1/accept', (_) {
        app.backend
          ..onPage(offersPath, [offerJson(status: 'ACCEPTED')])
          ..onPage(bookingsPath, [bookingJson()]);
        return (200, {'bookingId': 'b1'});
      });
    await openOffers(tester);
    expect(find.textContaining('Javobingiz kutilmoqda'), findsOneWidget);
    expect(find.text('+998 90 765 43 21'), findsNothing);

    await tapText(tester, 'Qabul qilish');

    expect(find.text('+998 90 765 43 21'), findsOneWidget);
    expect(find.textContaining('01A123BC'), findsOneWidget);
  });

  testWidgets('answers with another price', (tester) async {
    app.backend
      ..onPage(offersPath, [offerJson()])
      ..on('POST', '$offersPath/o1/counter', (_) {
        app.backend.onPage(offersPath, [
          offerJson(proposedByMe: true, price: 10000),
        ]);
        return (201, {'id': 'o2'});
      });
    await openOffers(tester);
    await tapText(tester, 'Boshqa narx');
    await tester.enterText(find.byType(TextFormField), '10000');
    await tapText(tester, 'Yuborish');

    expect(app.backend.sentTo('$offersPath/o1/counter'), {
      'pricePerPerson': 10000,
    });
    expect(find.text('Qabul qilish'), findsNothing);
    expect(find.text('Bekor qilish'), findsOneWidget);
  });

  testWidgets('refreshes the list when the offer has already expired', (
    tester,
  ) async {
    app.backend
      ..onPage(offersPath, [offerJson()])
      ..on('POST', '$offersPath/o1/accept', (_) {
        app.backend.onPage(offersPath, [offerJson(status: 'EXPIRED')]);
        return (409, {'code': 'OFFER_EXPIRED'});
      });
    await openOffers(tester);
    await tapText(tester, 'Qabul qilish');

    expect(find.text('Taklif muddati tugagan'), findsOneWidget);
    expect(find.text('Qabul qilish'), findsNothing);
  });

  testWidgets('rejects an offer', (tester) async {
    app.backend
      ..onPage(offersPath, [offerJson()])
      ..on('POST', '$offersPath/o1/reject', (_) {
        app.backend.onPage(offersPath, [offerJson(status: 'REJECTED')]);
        return (204, {});
      });
    await openOffers(tester);
    await tapText(tester, 'Rad etish');

    expect(find.textContaining('Rad etilgan'), findsOneWidget);
    expect(find.textContaining('Xatolik'), findsNothing);
  });

  testWidgets('cancels a booking only after confirmation', (tester) async {
    app.backend
      ..onPage(bookingsPath, [bookingJson()])
      ..on('POST', '$bookingsPath/b1/cancel', (_) {
        app.backend.onPage(bookingsPath, [bookingJson(status: 'CANCELLED')]);
        return (204, {});
      });
    await openOffers(tester);
    await tapText(tester, 'Kelishilgan');

    await tapText(tester, 'Bekor qilish');
    await tapText(tester, 'Orqaga');
    expect(app.backend.count('$bookingsPath/b1/cancel'), 0);

    await tapText(tester, 'Bekor qilish');
    await tapText(tester, 'Ha, bekor qilish');
    expect(find.textContaining('Bekor qilingan'), findsOneWidget);
    expect(find.text('+998 90 765 43 21'), findsNothing);
  });
}
