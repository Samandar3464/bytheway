import 'dart:async';

import 'package:bytheway/core/map/geo_point.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/app_harness.dart';
import 'support/fakes.dart';

const _here = GeoPoint(lat: 41.3512, lon: 69.2101);

void main() {
  late AppHarness app;

  setUp(() {
    app = AppHarness();
    app.store.token = 'refresh-1';
  });

  late Completer<GeoPoint?> search;

  Future<void> openMap(WidgetTester tester, String field) async {
    app.location.search = search = Completer();
    await app.open(tester);
    await tapText(tester, 'Haydovchi topish');
    await tapText(tester, field);
  }

  Future<void> tapMyLocation(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Turgan joyim'));
    await tester.pump();
  }

  testWidgets('button moves the map to the current place', (tester) async {
    await openMap(tester, 'Qayerga');
    expect(app.map.camera!.target, isNull);

    await tapMyLocation(tester);
    search.complete(_here);
    await tester.pumpAndSettle();
    expect(app.map.camera!.target, _here);
    await tapText(tester, 'Shu joyni tanlash');

    expect(find.text("41.3512-ko'cha"), findsOneWidget);
  });

  testWidgets('names the place under the pin while the map moves', (
    tester,
  ) async {
    app.map.next = _here;
    await openMap(tester, 'Qayerga');
    await tapText(tester, 'xaritani surish');
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text("41.3512-ko'cha"), findsOneWidget);
  });

  testWidgets('place without a street name never shows coordinates', (
    tester,
  ) async {
    app.map.next = _here;
    app.backend.on('POST', placeNamesPath, (_) => (200, {'name': null}));
    await openMap(tester, 'Qayerga');
    await tapText(tester, 'xaritani surish');
    await tapText(tester, 'Shu joyni tanlash');

    expect(find.text('Xaritada belgilangan joy'), findsOneWidget);
    expect(find.textContaining('41.35'), findsNothing);
  });

  testWidgets('pickup map opens at the current place', (tester) async {
    await openMap(tester, 'Qayerdan');
    search.complete(_here);
    await tester.pumpAndSettle();

    expect(app.map.camera!.target, _here);
  });

  testWidgets('does not pull the map away from the user', (tester) async {
    app.map.next = const GeoPoint(lat: 41.30, lon: 69.20);
    await openMap(tester, 'Qayerdan');
    await tapText(tester, 'xaritani surish');
    search.complete(_here);
    await tester.pumpAndSettle();
    await tapText(tester, 'Shu joyni tanlash');

    expect(find.text("41.3-ko'cha"), findsOneWidget);
  });

  testWidgets('asks for access only when the button is pressed', (
    tester,
  ) async {
    app.location.allowed = false;
    await openMap(tester, 'Qayerdan');
    expect(find.textContaining('ruxsat bering'), findsNothing);

    await tapMyLocation(tester);
    await tester.pumpAndSettle();

    expect(find.textContaining('ruxsat bering'), findsOneWidget);
  });

  testWidgets('says when the place is not found', (tester) async {
    await openMap(tester, 'Qayerga');
    await tapMyLocation(tester);
    search.complete(null);
    await tester.pumpAndSettle();

    expect(find.textContaining('aniqlanmadi'), findsOneWidget);
    expect(find.byTooltip('Turgan joyim'), findsOneWidget);
  });

  testWidgets('closing the map during the search is safe', (tester) async {
    await openMap(tester, 'Qayerga');
    await tapMyLocation(tester);
    await tester.tap(find.byType(BackButton));
    await tester.pump(const Duration(seconds: 1));
    search.complete(_here);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('opens the chosen place in Yandex Maps', (tester) async {
    app.map.next = _here;
    await openMap(tester, 'Qayerga');
    await tapText(tester, 'xaritani surish');
    await tapText(tester, 'Xaritalarda ochish');

    final link = app.openedLinks.single;
    expect(link.host, 'yandex.ru');
    expect(link.queryParameters['ll'], '69.2101,41.3512');
  });

  testWidgets('tells the server that the map was opened', (tester) async {
    await openMap(tester, 'Qayerga');

    expect(app.backend.count(mapOpeningsPath), 1);
  });
}
