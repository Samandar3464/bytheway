import 'package:bytheway/core/network/api_client.dart';
import 'package:bytheway/core/network/api_exception.dart';
import 'package:bytheway/core/network/http_client.dart';
import 'package:bytheway/core/session/session_controller.dart';
import 'package:bytheway/core/session/session_store.dart';
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fakes.dart';

void main() {
  const refreshPath = '/api/v1/auth/refresh';
  late FakeBackend backend;
  late FakeSessionStore store;
  late ProviderContainer container;
  late int issued;

  setUp(() {
    backend = FakeBackend();
    store = FakeSessionStore('refresh-0');
    issued = 0;
    container = ProviderContainer.test(
      retry: (_, _) => null,
      overrides: [
        sessionStoreProvider.overrideWithValue(store),
        publicHttpClientProvider.overrideWithValue(
          Dio()..httpClientAdapter = backend,
        ),
      ],
    );
    backend.on('POST', refreshPath, (_) => (200, sessionJson(++issued)));
    // Faqat oxirgi berilgan access token yaroqli.
    backend.on(
      'GET',
      '/data',
      (request) => request.headers['Authorization'] == 'Bearer access-$issued'
          ? (200, {'ok': true})
          : (401, {'code': 'UNAUTHENTICATED'}),
    );
  });

  test('renews token once for parallel requests', () async {
    final api = container.read(apiClientProvider);

    await Future.wait([api.get('/data'), api.get('/data'), api.get('/data')]);

    expect(backend.count(refreshPath), 1);
    expect(store.token, 'refresh-1');
  });

  test('renews expired token and repeats request', () async {
    final api = container.read(apiClientProvider);
    await api.get('/data');
    issued = 5;

    expect(await api.get('/data'), {'ok': true});
    expect(store.token, 'refresh-6');
  });

  test('ends session when refresh token is rejected', () async {
    backend.on(
      'POST',
      refreshPath,
      (_) => (401, {'code': 'REFRESH_TOKEN_INVALID'}),
    );

    await expectLater(
      container.read(apiClientProvider).get('/data'),
      throwsA(isA<ApiException>()),
    );

    expect(store.token, isNull);
    expect(container.read(sessionProvider).value, isNull);
  });

  test('logout during renewal is not undone', () async {
    final api = container.read(apiClientProvider);
    await container.read(sessionProvider.future);
    backend.on('POST', '/api/v1/auth/logout', (_) => (204, {}));
    late Future<void> logout;
    backend.on('POST', refreshPath, (_) {
      logout = container.read(sessionProvider.notifier).end();
      return (200, sessionJson(++issued));
    });

    await expectLater(api.get('/data'), throwsA(isA<ApiException>()));
    await logout;

    expect(store.token, isNull);
    expect(container.read(sessionProvider).value, isNull);
  });

  test('keeps session when there is no network', () async {
    backend.offline = true;

    await expectLater(
      container.read(apiClientProvider).get('/data'),
      throwsA(
        isA<ApiException>().having((e) => e.code, 'code', ApiException.network),
      ),
    );

    expect(store.token, 'refresh-0');
    expect(container.read(sessionProvider).value, isNotNull);
  });
}
