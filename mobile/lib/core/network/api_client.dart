import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../session/session_controller.dart';
import 'api_exception.dart';
import 'http_client.dart';
import 'server_clock.dart';

/// Himoyalangan so'rovlar: tokenni qo'yadi, eskirsa yangilab, bir marta
/// qayta yuboradi.
class ApiClient {
  const ApiClient(this._dio, this._session, this._clock);

  static const _pageSize = 50;

  final Dio _dio;
  final SessionController Function() _session;
  final ServerClock _clock;

  Future<Map<String, dynamic>> get(String path) => _sendJson('GET', path);

  Future<Uint8List> getBytes(String path) async {
    final bytes = await _send<List<int>>(
      'GET',
      path,
      responseType: ResponseType.bytes,
    );
    return Uint8List.fromList(bytes ?? const []);
  }

  Future<Map<String, dynamic>> delete(String path) => _sendJson('DELETE', path);

  /// Ro'yxatning birinchi sahifasi: eng yangi yoki eng mos yozuvlar.
  Future<List<T>> getPage<T>(
    String path,
    T Function(Map<String, dynamic> json) parse, {
    int size = _pageSize,
    Map<String, String> filter = const {},
  }) async {
    final query = Uri(queryParameters: {'size': '$size', ...filter}).query;
    final page = await get('$path?$query');
    return [
      for (final item in page['items'] as List)
        parse(item as Map<String, dynamic>),
    ];
  }

  Future<Map<String, dynamic>> post(
    String path, [
    Map<String, Object?> body = const {},
  ]) => _sendJson('POST', path, body: () => body);

  Future<Map<String, dynamic>> put(String path, Map<String, Object?> body) =>
      _sendJson('PUT', path, body: () => body);

  /// [form] funksiya, chunki FormData'ni ikkinchi marta yuborib bo'lmaydi.
  Future<Map<String, dynamic>> postForm(
    String path,
    FormData Function() form,
  ) => _sendJson('POST', path, body: form);

  Future<Map<String, dynamic>> putForm(String path, FormData Function() form) =>
      _sendJson('PUT', path, body: form);

  Future<Map<String, dynamic>> _sendJson(
    String method,
    String path, {
    Object Function()? body,
  }) async =>
      await _send<Map<String, dynamic>>(method, path, body: body) ??
      const {}; // 204 javobida tana yo'q

  Future<T?> _send<T>(
    String method,
    String path, {
    Object Function()? body,
    ResponseType responseType = ResponseType.json,
  }) async {
    var token = (await _session().current())?.accessToken ?? '';
    if (token.isEmpty) token = await _renewToken();
    try {
      return await _request(method, path, token, body?.call(), responseType);
    } on ApiException catch (error) {
      if (error.status != 401) rethrow;
    }
    return _request(
      method,
      path,
      await _renewToken(),
      body?.call(),
      responseType,
    );
  }

  Future<String> _renewToken() async {
    final session = await _session().refresh();
    if (session == null) {
      throw const ApiException('SESSION_ENDED', status: 401);
    }
    return session.accessToken;
  }

  Future<T?> _request<T>(
    String method,
    String path,
    String token,
    Object? body,
    ResponseType responseType,
  ) async {
    try {
      final response = await _dio.request<T>(
        path,
        data: body,
        options: Options(
          method: method,
          responseType: responseType,
          headers: {'Authorization': 'Bearer $token'},
        ),
      );
      _clock.sync(response.headers.value(HttpHeaders.dateHeader));
      return response.data;
    } on DioException catch (error) {
      throw ApiException.from(error);
    }
  }
}

final apiClientProvider = Provider<ApiClient>(
  (ref) => ApiClient(
    ref.watch(publicHttpClientProvider),
    () => ref.read(sessionProvider.notifier),
    ref.watch(serverClockProvider),
  ),
);
