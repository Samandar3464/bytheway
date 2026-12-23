import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

void main() {
  late AppHarness app;

  setUp(() {
    app = AppHarness();
    app.store.token = 'refresh-1';
    app.backend.onPage(bookingsPath, [bookingJson(status: 'COMPLETED')]);
  });

  Future<void> openBookings(WidgetTester tester) async {
    await app.open(tester);
    await tapText(tester, 'Kelishuv');
    await tapText(tester, 'Kelishilgan');
  }

  testWidgets('completed ride is rated once', (tester) async {
    app.backend.on('POST', '$bookingsPath/b1/rating', (_) {
      app.backend.on(
        'GET',
        givenRatingsPath,
        (_) => (
          200,
          {
            'items': [
              {'bookingId': 'b1', 'score': 4},
            ],
          },
        ),
      );
      return (204, {});
    });
    await openBookings(tester);
    expect(find.text('Baholash'), findsNothing);
    await tapText(tester, 'Vali');

    await tapText(tester, 'Baholash');
    await tester.tap(find.byTooltip('4'));
    await tester.enterText(find.byType(TextField), 'Vaqtida keldi ');
    await tester.pump();
    await tapText(tester, 'Yuborish');

    expect(app.backend.sentTo('$bookingsPath/b1/rating'), {
      'score': 4,
      'comment': 'Vaqtida keldi',
    });
    expect(find.text("Siz qo'ygan baho: 4"), findsOneWidget);
    expect(find.text('Baholash'), findsNothing);
  });

  testWidgets('rating is not sent without stars', (tester) async {
    await openBookings(tester);
    await tapText(tester, 'Vali');
    await tapText(tester, 'Baholash');
    await tapText(tester, 'Yuborish');

    expect(find.text("Safar qanday o'tdi?"), findsOneWidget);
    expect(app.backend.count('$bookingsPath/b1/rating'), 0);
  });

  testWidgets('finished ride collapses again on the second tap', (
    tester,
  ) async {
    await openBookings(tester);
    expect(find.text('Shikoyat qilish'), findsNothing);

    await tapText(tester, 'Vali');
    expect(find.text('Shikoyat qilish'), findsOneWidget);

    await tapText(tester, 'Vali');
    expect(find.text('Shikoyat qilish'), findsNothing);
  });

  testWidgets('unfinished ride cannot be rated', (tester) async {
    app.backend.onPage(bookingsPath, [bookingJson()]);
    await openBookings(tester);

    expect(find.text('Baholash'), findsNothing);
  });

  testWidgets('profile shows own rating', (tester) async {
    app.backend.on(
      'GET',
      '/api/v1/ratings/mine',
      (_) => (
        200,
        {
          'rating': {'average': 4.7, 'count': 12},
        },
      ),
    );
    await app.open(tester);
    await tapText(tester, 'Profil');

    expect(find.textContaining('4,7 (12)'), findsOneWidget);
  });
}
