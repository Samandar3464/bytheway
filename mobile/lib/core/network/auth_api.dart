import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../language/app_language.dart';
import '../session/session.dart';
import '../session/started_login.dart';
import 'api_exception.dart';
import 'http_client.dart';

/// Token talab qilmaydigan so'rovlar.
class AuthApi {
  const AuthApi(this._dio);

  final Dio _dio;

  Future<StartedLogin> startLogin(String phone) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/v1/auth/login-requests',
        data: {'phone': phone},
      );
      return StartedLogin.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.from(error);
    }
  }

  Future<Session> confirmLogin(String id, String code, AppLanguage language) =>
      _openSession('/api/v1/auth/login-requests/$id/confirm', {
        'code': code,
        'language': language.code,
      });

  Future<Session> refresh(String refreshToken) =>
      _openSession('/api/v1/auth/refresh', {'refreshToken': refreshToken});

  Future<void> logout(String refreshToken) async {
    try {
      await _dio.post<void>(
        '/api/v1/auth/logout',
        data: {'refreshToken': refreshToken},
      );
    } on DioException catch (error) {
      throw ApiException.from(error);
    }
  }

  Future<Session> _openSession(String path, Map<String, String> body) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(path, data: body);
      return Session.fromJson(response.data!);
    } on DioException catch (error) {
      throw ApiException.from(error);
    }
  }
}

final authApiProvider = Provider<AuthApi>(
  (ref) => AuthApi(ref.watch(publicHttpClientProvider)),
);
