import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/session_controller.dart';
import 'api_exception.dart';
import 'http_client.dart';

/// Himoyalangan so'rovlar: tokenni qo'yadi, eskirsa yangilab, bir marta
/// qayta yuboradi.
class ApiClient {
  const ApiClient(this._dio, this._session);

  static const _pageSize = 50;

  final Dio _dio;
  final SessionController Function() _session;

  Future<Map<String, dynamic>> get(String path) => _send('GET', path);

  /// Ro'yxatning birinchi sahifasi: eng yangi yoki eng mos yozuvlar.
  Future<List<T>> getPage<T>(
    String path,
    T Function(Map<String, dynamic> json) parse, {
    int size = _pageSize,
  }) async {
    final page = await get('$path?size=$size');
    return [
      for (final item in page['items'] as List)
        parse(item as Map<String, dynamic>),
    ];
  }

  Future<Map<String, dynamic>> post(
    String path, [
    Map<String, Object?> body = const {},
  ]) => _send('POST', path, body: () => body);

  Future<Map<String, dynamic>> put(String path, Map<String, Object?> body) =>
      _send('PUT', path, body: () => body);

  /// [form] funksiya, chunki FormData'ni ikkinchi marta yuborib bo'lmaydi.
  Future<Map<String, dynamic>> postForm(
    String path,
    FormData Function() form,
  ) => _send('POST', path, body: form);

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    Object Function()? body,
  }) async {
    var token = (await _session().current())?.accessToken ?? '';
    if (token.isEmpty) token = await _renewToken();
    try {
      return await _request(method, path, token, body?.call());
    } on ApiException catch (error) {
      if (error.status != 401) rethrow;
    }
    return _request(method, path, await _renewToken(), body?.call());
  }

  Future<String> _renewToken() async {
    final session = await _session().refresh();
    if (session == null) {
      throw const ApiException('SESSION_ENDED', status: 401);
    }
    return session.accessToken;
  }

  Future<Map<String, dynamic>> _request(
    String method,
    String path,
    String token,
    Object? body,
  ) async {
    try {
      final response = await _dio.request<Map<String, dynamic>>(
        path,
        data: body,
        options: Options(
          method: method,
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      return response.data ?? const {}; // 204 javobida tana yo'q
    } on DioException catch (error) {
      throw ApiException.from(error);
    }
  }
}

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    ref.watch(publicHttpClientProvider),
    () => ref.read(sessionProvider.notifier),
  ),
);
