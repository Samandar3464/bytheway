import 'package:dio/dio.dart';

/// Backend qaytargan `code` yoki tarmoq xatosi.
class ApiException implements Exception {
  const ApiException(this.code, {this.status});

  factory ApiException.from(DioException error) {
    final response = error.response;
    if (response == null) return const ApiException(network);
    final body = response.data;
    final code = body is Map<String, dynamic> ? body['code'] : null;
    return ApiException(
      code is String ? code : unknown,
      status: response.statusCode,
    );
  }

  static const network = 'NETWORK';
  static const unknown = 'UNKNOWN';

  final String code;
  final int? status;

  bool get endsSession => status == 401 || code == 'USER_BLOCKED';

  @override
  String toString() => 'ApiException($code, $status)';
}
