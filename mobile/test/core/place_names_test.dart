import 'package:bytheway/core/map/geo_point.dart';
import 'package:bytheway/core/map/place_names.dart';
import 'package:bytheway/core/network/http_client.dart';
import 'package:bytheway/core/session/session_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  const point = GeoPoint(lat: 41.3, lon: 69.2);
  late FakeBackend backend;
  late ProviderContainer container;

  setUp(() {
    backend = FakeBackend()
      ..on('POST', '/api/v1/auth/refresh', (_) => (200, sessionJson(1)));
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        sessionStoreProvider.overrideWithValue(FakeSessionStore('refresh-0')),
        publicHttpClientProvider.overrideWithValue(
          Dio()..httpClientAdapter = backend,
        ),
      ],
    );
  });

  /// Nomni ko'rsatadigan ekran ochilib yopiladi.
  Future<String?> show() async {
    final screen = container.listen(placeNameProvider(point), (_, _) {});
    final name = await container.read(placeNameProvider(point).future);
    screen.close();
    await container.pump();
    return name;
  }

  test('asks again when the name is incomplete', () async {
    backend.on(
      'POST',
      placeNamesPath,
      (_) => (200, {'name': 'IT Park', 'complete': false}),
    );
    expect(await show(), 'IT Park');

    backend.on(
      'POST',
      placeNamesPath,
      (_) => (200, {'name': 'Navoiy, IT Park', 'complete': true}),
    );
    expect(await show(), 'Navoiy, IT Park');
  });

  test('remembers a found name', () async {
    await show();
    await show();

    expect(backend.count(placeNamesPath), 1);
  });
}
