import 'package:bytheway/core/live/live_signal.dart';
import 'package:bytheway/core/map/geo_point.dart';
import 'package:bytheway/core/map/live_car_map.dart';
import 'package:bytheway/core/map/navigator_link.dart';
import 'package:bytheway/features/trip/presentation/ride_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

void main() {
  late AppHarness app;

  setUp(() {
    app = AppHarness();
    app.store.token = 'refresh-1';
    app.backend.on(
      'GET',
      verificationPath,
      (_) => (200, verificationJson('APPROVED')),
    );
  });

  Future<void> openTrip(WidgetTester tester, String status) async {
    app.backend.onPage(tripsPath, [
      tripJson(status: status == 'Rejalangan' ? 'PLANNED' : 'ACTIVE'),
    ]);
    await app.open(tester);
    await openDriverHome(tester);
    await tester.tap(find.textContaining(status));
    await tester.pumpAndSettle();
  }

  testWidgets('location is shared only while the trip is active', (
    tester,
  ) async {
    app.backend
      ..on('POST', '$tripsPath/t1/start', (_) {
        app.backend.onPage(tripsPath, [tripJson(status: 'ACTIVE')]);
        return (200, tripJson(status: 'ACTIVE'));
      })
      ..on('POST', '$tripsPath/t1/location', (_) => (204, {}))
      ..on('POST', '$tripsPath/t1/complete', (_) {
        app.backend.onPage(tripsPath, [tripJson(status: 'COMPLETED')]);
        return (200, tripJson(status: 'COMPLETED'));
      });
    await openTrip(tester, 'Rejalangan');
    expect(app.location.isWatching, isFalse);

    await tapText(tester, 'Safarni boshlash');
    expect(app.location.isWatching, isTrue);
    app.location.move(const GeoPoint(lat: 41.3, lon: 69.21));
    await tester.pumpAndSettle();
    expect(app.backend.sentTo('$tripsPath/t1/location'), {
      'lat': 41.3,
      'lon': 69.21,
    });

    await tapText(tester, 'Safarni yakunlash');
    expect(app.location.isWatching, isFalse);
  });

  testWidgets('trip does not start without location permission', (
    tester,
  ) async {
    app.location.allowed = false;
    await openTrip(tester, 'Rejalangan');
    await tapText(tester, 'Safarni boshlash');

    expect(find.textContaining("GPS'ni yoqing"), findsOneWidget);
    expect(app.backend.count('$tripsPath/t1/start'), 0);
  });

  testWidgets('continues sharing location after the app is reopened', (
    tester,
  ) async {
    app.backend.onPage(tripsPath, [tripJson(status: 'ACTIVE')]);
    await app.open(tester);

    expect(app.location.isWatching, isTrue);
  });

  testWidgets('continues after GPS was turned off and on again', (
    tester,
  ) async {
    app.backend.onPage(tripsPath, [tripJson(status: 'ACTIVE')]);
    await app.open(tester);
    app.location.fail();
    await tester.pumpAndSettle();
    expect(app.location.isWatching, isFalse);
    expect(find.textContaining("GPS'ni yoqing"), findsOneWidget);

    tester.binding
      ..handleAppLifecycleStateChanged(AppLifecycleState.inactive)
      ..handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(app.location.isWatching, isTrue);
  });

  testWidgets('driver marks the passenger picked up and dropped off', (
    tester,
  ) async {
    app.backend
      ..onPage(bookingsPath, [bookingJson(iAmDriver: true)])
      ..on('POST', '$bookingsPath/b1/pickup', (_) {
        app.backend.onPage(bookingsPath, [
          bookingJson(iAmDriver: true, status: 'PICKED_UP'),
        ]);
        return (204, {});
      })
      ..on('POST', '$bookingsPath/b1/dropoff', (_) {
        app.backend.onPage(bookingsPath, [
          bookingJson(iAmDriver: true, status: 'COMPLETED'),
        ]);
        return (204, {});
      });
    await openTrip(tester, "Yo'lda");

    await tapText(tester, 'Chiqdi');
    expect(find.text('Kelmadi'), findsNothing);
    await tapText(tester, 'Tushdi');
    expect(find.textContaining('Yakunlangan'), findsOneWidget);
    expect(find.text("Yo'lni ochish"), findsNothing);
  });

  testWidgets('highlights the earliest passenger still to be picked up', (
    tester,
  ) async {
    Map<String, dynamic> ride(String name, String status, int minute) => {
      ...bookingJson(iAmDriver: true, status: status),
      'id': name,
      'counterpartName': name,
      'pickupAt': DateTime.utc(2030, 1, 10, 4, minute).toIso8601String(),
    };
    app.backend.onPage(bookingsPath, [
      ride('Later', 'ACCEPTED', 30),
      ride('Next', 'ACCEPTED', 20),
      ride('Riding', 'PICKED_UP', 10),
    ]);
    await openTrip(tester, "Yo'lda");

    final badge = find.text("Keyingi yo'lovchi");
    expect(badge, findsOneWidget);
    expect(
      find.descendant(
        of: find.ancestor(of: badge, matching: find.byType(RideCard)),
        matching: find.text('Next'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('driver answers an offer inside the trip', (tester) async {
    void onTripOffers(List<Map<String, Object?>> offers) =>
        app.backend.onPage(offersPath, offers, filter: '&tripId=t1');
    final offer = {...offerJson(), 'iAmDriver': true};
    onTripOffers([
      offer,
      {...offer, 'id': 'o2', 'status': 'EXPIRED', 'counterpartName': 'Dilshod'},
    ]);
    app.backend
      ..onPage(bookingsPath, [])
      ..on('POST', '$offersPath/o1/accept', (_) {
        onTripOffers([
          {...offer, 'status': 'ACCEPTED'},
        ]);
        app.backend.onPage(bookingsPath, [bookingJson(iAmDriver: true)]);
        return (200, {'bookingId': 'b1'});
      });
    await openTrip(tester, 'Rejalangan');
    expect(find.text('Takliflar'), findsOneWidget);
    expect(find.text('Dilshod'), findsNothing);

    await tapText(tester, 'Qabul qilish');

    expect(find.text('Takliflar'), findsNothing);
    expect(find.text("Kelishilgan yo'lovchilar"), findsOneWidget);
    expect(find.byType(RideCard), findsOneWidget);
  });

  testWidgets('finished trip still shows its passengers', (tester) async {
    app.backend
      ..onPage(tripsPath, [tripJson(status: 'COMPLETED')])
      ..onPage(bookingsPath, [
        bookingJson(iAmDriver: true, status: 'COMPLETED'),
      ]);
    await app.open(tester);
    await openDriverHome(tester);
    await tester.tap(find.textContaining('Yakunlangan'));
    await tester.pumpAndSettle();

    expect(find.byType(RideCard), findsOneWidget);
    expect(find.text('Safarni boshlash'), findsNothing);
  });

  testWidgets('planned trip has no marks yet', (tester) async {
    app.backend.onPage(bookingsPath, [bookingJson(iAmDriver: true)]);
    await openTrip(tester, 'Rejalangan');

    expect(find.text("Yo'lni ochish"), findsOneWidget);
    expect(find.text('Chiqdi'), findsNothing);
    expect(find.text("Keyingi yo'lovchi"), findsNothing);
  });

  group('passenger', () {
    Future<void> openBooking(WidgetTester tester) async {
      app.backend.onPage(bookingsPath, [bookingJson()]);
      await app.open(tester);
      await tapText(tester, 'Kelishuv');
      await tapText(tester, 'Kelishilgan');
    }

    testWidgets('sees how far the driver is and gets updates', (tester) async {
      await openBooking(tester);
      expect(find.text("Haydovchi hali yo'lga chiqmagan"), findsOneWidget);

      app.backend.on(
        'GET',
        '$bookingsPath/b1/approach',
        (_) => (200, approachJson()),
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(
        find.text('Haydovchi 2,2 km uzoqda, taxminan 5 daqiqa'),
        findsOneWidget,
      );
    });

    testWidgets('follows the driver on the map until getting in', (
      tester,
    ) async {
      void driverAt(double lon) => app.backend.on(
        'GET',
        '$bookingsPath/b1/approach',
        (_) => (200, approachJson(carLon: lon)),
      );
      GeoPoint car() => tester.widget<LiveCarMap>(find.byType(LiveCarMap)).car;

      await openBooking(tester);
      expect(find.text("Haydovchini xaritada ko'rish"), findsNothing);

      driverAt(69.20);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      await tapText(tester, "Haydovchini xaritada ko'rish");
      expect(car(), const GeoPoint(lat: 41.30, lon: 69.20));
      expect(find.textContaining('OpenStreetMap'), findsOneWidget);

      driverAt(69.21);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(car(), const GeoPoint(lat: 41.30, lon: 69.21));

      app.backend.onPage(bookingsPath, [bookingJson(status: 'PICKED_UP')]);
      app.live.send(LiveSignal.bookingUpdated);
      await tester.pumpAndSettle();
      expect(find.byType(LiveCarMap), findsNothing);
      expect(find.text('Kelishuv'), findsWidgets);
    });

    testWidgets('map follows the car until moved by hand', (tester) async {
      void driverAt(double lon) => app.backend.on(
        'GET',
        '$bookingsPath/b1/approach',
        (_) => (200, approachJson(carLon: lon)),
      );
      Future<void> refresh() async {
        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
      }

      final car = find.byIcon(Icons.directions_car);
      bool onScreen() => tester
          .getRect(find.byType(LiveCarMap))
          .contains(tester.getCenter(car));

      driverAt(69.20);
      await openBooking(tester);
      await tapText(tester, "Haydovchini xaritada ko'rish");
      driverAt(69.10);
      await refresh();
      expect(onScreen(), isTrue);
      expect(find.byTooltip('Mashinaga qaytish'), findsNothing);

      await tester.drag(find.byType(LiveCarMap), const Offset(-120, 0));
      await tester.pumpAndSettle();
      driverAt(68.90);
      await refresh();
      expect(car.evaluate().isNotEmpty && onScreen(), isFalse);

      await tester.tap(find.byTooltip('Mashinaga qaytish'));
      await tester.pumpAndSettle();
      expect(onScreen(), isTrue);
      expect(find.byTooltip('Mashinaga qaytish'), findsNothing);
    });

    testWidgets('is told when a driver who had arrived goes silent', (
      tester,
    ) async {
      app.backend.on(
        'GET',
        '$bookingsPath/b1/approach',
        (_) => (
          200,
          approachJson(
            state: 'ARRIVED',
            updatedAt: DateTime.now().subtract(const Duration(minutes: 3)),
          ),
        ),
      );
      await openBooking(tester);

      expect(find.textContaining('aloqa uzilgan'), findsOneWidget);
      expect(find.text('Haydovchi yetib keldi'), findsNothing);
    });

    testWidgets('sees the driver when the phone clock is ahead', (
      tester,
    ) async {
      final serverTime = DateTime.now().subtract(const Duration(minutes: 10));
      app.backend
        ..clock = serverTime
        ..on(
          'GET',
          '$bookingsPath/b1/approach',
          (_) => (200, approachJson(updatedAt: serverTime)),
        );
      await openBooking(tester);

      expect(find.textContaining('aloqa uzilgan'), findsNothing);
      expect(find.textContaining('2,2 km uzoqda'), findsOneWidget);
    });

    testWidgets('is not told the driver has not left when it is unknown', (
      tester,
    ) async {
      app.backend.on(
        'GET',
        '$bookingsPath/b1/approach',
        (_) => (500, {'code': 'INTERNAL_ERROR'}),
      );
      await openBooking(tester);
      expect(
        find.text("Haydovchi joyini hozir bilib bo'lmadi"),
        findsOneWidget,
      );
      expect(find.text("Haydovchi hali yo'lga chiqmagan"), findsNothing);

      app.backend.on(
        'GET',
        '$bookingsPath/b1/approach',
        (_) => (200, approachJson()),
      );
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.textContaining('2,2 km uzoqda'), findsOneWidget);
    });

    testWidgets('is told when the driver is silent', (tester) async {
      app.backend.on(
        'GET',
        '$bookingsPath/b1/approach',
        (_) => (
          200,
          approachJson(
            updatedAt: DateTime.now().subtract(const Duration(minutes: 3)),
          ),
        ),
      );
      await openBooking(tester);

      expect(find.textContaining('aloqa uzilgan'), findsOneWidget);
    });
  });

  test('route link leads from the current place to the point by car', () {
    const target = GeoPoint(lat: 41.3, lon: 69.22);
    expect(
      Uri.decodeFull(yandexMapsAppLink(target).toString()),
      'yandexmaps://maps.yandex.ru/?rtext=~41.3,69.22&rtt=auto',
    );
    expect(
      Uri.decodeFull(yandexMapsWebLink(target).toString()),
      'https://yandex.ru/maps/?rtext=~41.3,69.22&rtt=auto',
    );
  });
}
