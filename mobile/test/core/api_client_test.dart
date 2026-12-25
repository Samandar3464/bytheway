import 'dart:async';

import 'package:bytheway/core/network/api_client.dart';
import 'package:bytheway/core/network/api_exception.dart';
import 'package:bytheway/core/network/auth_api.dart';
import 'package:bytheway/core/network/http_client.dart';
import 'package:bytheway/core/session/session.dart';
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

  test('stays signed out when the token arrives after logout', () async {
    final auth = _SlowAuthApi();
    final container = ProviderContainer.test(
      overrides: [
        sessionStoreProvider.overrideWithValue(store),
        authApiProvider.overrideWithValue(auth),
      ],
    );
    await container.read(sessionProvider.future);
    final session = container.read(sessionProvider.notifier);

    final refreshed = session.refresh();
    await session.end();
    auth.answer.complete(
      const Session(accessToken: 'access-1', refreshToken: 'refresh-1'),
    );

    expect(await refreshed, isNull);
    expect(store.token, isNull);
    expect(container.read(sessionProvider).value, isNull);
  });
}

class _SlowAuthApi extends AuthApi {
  _SlowAuthApi() : super(Dio());

  final answer = Completer<Session>();

  @override
  Future<Session> refresh(String refreshToken) => answer.future;

  @override
  Future<void> logout(String refreshToken) async {}
}
