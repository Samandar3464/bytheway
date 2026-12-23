import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

const _photoPath = '/api/v1/me/photo';

/// Bitta pikselli PNG.
final _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==',
);

void main() {
  late AppHarness app;

  setUp(() {
    app = AppHarness()..store.token = 'refresh-1';
    app.backend.on('GET', '/api/v1/photos/p1', (_) => (200, _pixel));
  });

  Future<void> openProfile(WidgetTester tester) async {
    await app.open(tester);
    await tapText(tester, 'Profil');
  }

  testWidgets('uploads chosen photo and shows it', (tester) async {
    app.backend.on('PUT', _photoPath, (_) => (200, profileJson(photoId: 'p1')));
    await openProfile(tester);
    expect(find.text('A'), findsOneWidget);

    await tester.tap(find.byTooltip("Rasm qo'shish"));
    await tester.pumpAndSettle();
    expect(find.text("O'chirish"), findsNothing);
    await tapText(tester, 'Galereyadan tanlash');

    final sent = app.backend.requests.singleWhere((r) => r.path == _photoPath);
    expect((sent.data as FormData).files.single.key, 'photo');
    expect(app.backend.count('/api/v1/photos/p1'), 1);
    expect(find.byType(Image), findsOneWidget);
    expect(find.byTooltip('Almashtirish'), findsOneWidget);
  });

  testWidgets('removes photo', (tester) async {
    app.backend
      ..on('GET', '/api/v1/me', (_) => (200, profileJson(photoId: 'p1')))
      ..on('DELETE', _photoPath, (_) => (200, profileJson()));
    await openProfile(tester);

    await tester.tap(find.byTooltip('Almashtirish'));
    await tester.pumpAndSettle();
    await tapText(tester, "O'chirish");

    expect(find.byType(Image), findsNothing);
    expect(find.byTooltip("Rasm qo'shish"), findsOneWidget);
  });

  testWidgets('explains why photo was refused and keeps the old one', (
    tester,
  ) async {
    app.backend
      ..on('GET', '/api/v1/me', (_) => (200, profileJson(photoId: 'p1')))
      ..on('PUT', _photoPath, (_) => (400, {'code': 'PHOTO_TOO_LARGE'}));
    await openProfile(tester);

    await tester.tap(find.byTooltip('Almashtirish'));
    await tester.pumpAndSettle();
    await tapText(tester, 'Suratga olish');

    expect(
      find.text("Rasm o'lchami juda katta, boshqasini tanlang"),
      findsOneWidget,
    );
    expect(find.byType(Image), findsOneWidget);
  });

  testWidgets('shows photo of the other side on an offer', (tester) async {
    app.backend.onPage(offersPath, [
      {...offerJson(), 'counterpartPhotoId': 'p1'},
      {...offerJson(), 'id': 'o2', 'counterpartName': 'Sardor'},
    ]);
    await app.open(tester);

    await tapText(tester, 'Kelishuv');

    expect(find.byType(Image), findsOneWidget);
    expect(find.text('S'), findsOneWidget);
  });
}
