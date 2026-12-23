import 'package:bytheway/features/feedback/domain/complaint_reason.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

void main() {
  const complaintPath = '$bookingsPath/b1/complaint';
  late AppHarness app;

  setUp(() {
    app = AppHarness();
    app.store.token = 'refresh-1';
    app.backend.onPage(bookingsPath, [bookingJson()]);
  });

  Future<void> openComplaint(WidgetTester tester) async {
    await app.open(tester);
    await tapText(tester, 'Kelishuv');
    await tapText(tester, 'Kelishilgan');
    await tapText(tester, 'Shikoyat qilish');
  }

  Future<void> choose(WidgetTester tester, String reason) async {
    await tester.tap(find.byType(DropdownButtonFormField<ComplaintReason>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(reason).last);
    await tester.pumpAndSettle();
  }

  testWidgets('complaint is sent with its reason', (tester) async {
    app.backend.on('POST', complaintPath, (_) => (204, {}));
    await openComplaint(tester);
    await choose(tester, "Kelishilgan narxni o'zgartirdi");
    await tapText(tester, 'Yuborish');

    expect(app.backend.sentTo(complaintPath), {
      'reason': 'PRICE_CHANGED',
      'comment': '',
    });
    expect(find.textContaining('administrator'), findsOneWidget);
  });

  testWidgets('other reason needs an explanation', (tester) async {
    app.backend.on('POST', complaintPath, (_) => (204, {}));
    await openComplaint(tester);
    await choose(tester, 'Boshqa sabab');
    await tapText(tester, 'Yuborish');
    expect(app.backend.count(complaintPath), 0);

    await tester.enterText(
      find.byType(TextFormField).last,
      "Boshqa yo'ldan ketdi",
    );
    await tapText(tester, 'Yuborish');
    expect(app.backend.count(complaintPath), 1);
  });

  testWidgets('second complaint shows why it was refused', (tester) async {
    app.backend.on(
      'POST',
      complaintPath,
      (_) => (409, {'code': 'ALREADY_COMPLAINED'}),
    );
    await openComplaint(tester);
    await choose(tester, 'Kelmadi');
    await tapText(tester, 'Yuborish');

    expect(find.textContaining('qabul qilingan'), findsOneWidget);
  });
}
