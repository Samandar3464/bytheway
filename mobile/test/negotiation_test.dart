import 'package:bytheway/core/map/geo_point.dart';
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
    await tester.tap(find.textContaining('Vali'));
    await tester.pumpAndSettle();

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
    await tapText(tester, 'Haydovchi');
    await tester.tap(find.textContaining('Rejalangan'));
    await tester.pumpAndSettle();
    await tapText(tester, "Yo'lingizdagi yo'lovchilar");

    expect(find.textContaining("Qo'shimcha yo'l: 1,2 km"), findsOneWidget);
    await tester.tap(find.textContaining('Olim'));
    await tester.pumpAndSettle();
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
    await tapText(tester, 'Haydovchi');
    await tester.tap(find.textContaining('Rejalangan'));
    await tester.pumpAndSettle();
    await tapText(tester, "Yo'lingizdagi yo'lovchilar");
    await tapText(tester, "Xaritada ko'rish");

    const pickup = GeoPoint(lat: 41.30, lon: 69.22);
    const dropoff = GeoPoint(lat: 41.30, lon: 69.27);
    expect(app.map.shownRide, (pickup, dropoff));
    await tapText(tester, 'Xaritalarda ochish');
    expect(app.openedLinks, [yandexMapsRouteLink(pickup, dropoff)]);

    await tapText(tester, 'Narx taklif qilish');
    await tapText(tester, 'Yuborish');
    expect(
      app.backend.sentTo(offersPath),
      containsPair('pricePerPerson', 9000),
    );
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
    await tapText(tester, 'Haydovchi');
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
