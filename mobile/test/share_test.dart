import 'package:flutter_test/flutter_test.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

void main() {
  late AppHarness app;

  setUp(() {
    app = AppHarness();
    app.store.token = 'refresh-1';
  });

  Future<void> openBooking(
    WidgetTester tester,
    Map<String, Object?> booking,
  ) async {
    app.backend.onPage(bookingsPath, [booking]);
    await app.open(tester);
    await tapText(tester, 'Kelishuv');
    await tapText(tester, 'Kelishilgan');
  }

  testWidgets('passenger shares the driver, car and route without phone', (
    tester,
  ) async {
    await openBooking(tester, bookingJson());
    await tapText(tester, 'Ulashish');

    final text = app.share.shared.single;
    expect(text, contains('Haydovchi: Vali'));
    expect(text, contains('Cobalt, Oq, 01A123BC'));
    expect(text, contains('https://yandex.ru/maps/?rtext='));
    expect(text, isNot(contains('+998')));
  });

  testWidgets('finished ride is not shared', (tester) async {
    await openBooking(tester, bookingJson(status: 'COMPLETED'));
    await tapText(tester, 'Vali');

    expect(find.text('Ulashish'), findsNothing);
  });
}
