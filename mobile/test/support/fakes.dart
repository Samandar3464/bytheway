import 'dart:convert';
import 'dart:typed_data';

import 'package:bytheway/core/session/session_store.dart';
import 'package:bytheway/features/auth/domain/telegram_sign_in.dart';
import 'package:bytheway/features/driver/presentation/photo_picker.dart';
import 'package:dio/dio.dart';

class FakeSessionStore implements SessionStore {
  FakeSessionStore([this.token]);

  String? token;

  @override
  Future<String?> readRefreshToken() async => token;

  @override
  Future<void> writeRefreshToken(String value) async => token = value;

  @override
  Future<void> clear() async => token = null;
}

class FakeTelegramSignIn implements TelegramSignIn {
  String? idToken = 'telegram-token';

  @override
  Future<String?> requestIdToken() async => idToken;
}

class FakePhotoPicker implements PhotoPicker {
  FakePhotoPicker(this.path);

  final String path;

  @override
  Future<String?> pick({required bool fromCamera}) async => path;
}

typedef Reply = (int status, Object body);

/// Backend o'rnini bosadi: haqiqiy Dio ishlaydi, faqat tarmoq soxta.
class FakeBackend implements HttpClientAdapter {
  final requests = <RequestOptions>[];
  final _replies = <String, Reply Function(RequestOptions)>{};
  bool offline = false;

  void on(String method, String path, Reply Function(RequestOptions) reply) =>
      _replies['$method $path'] = reply;

  int count(String path) =>
      requests.where((request) => request.path == path).length;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    if (offline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'offline',
      );
    }
    final (status, body) = _replies['${options.method} ${options.path}']!(
      options,
    );
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, Object?> sessionJson(int number) => {
  'accessToken': 'access-$number',
  'refreshToken': 'refresh-$number',
};

Map<String, Object?> profileJson({
  String name = 'Ali',
  String language = 'UZ',
}) => {
  'id': '1',
  'name': name,
  'phone': '+998901234567',
  'language': language,
  'photoUrl': null,
  'role': 'USER',
};

Map<String, Object?> verificationJson(String status, {String? reason}) => {
  'id': '1',
  'status': status,
  'submittedAt': '2026-12-22T10:00:00Z',
  'rejectionReason': reason,
  'vehicle': {
    'model': 'Cobalt',
    'plate': '01A123BC',
    'color': 'Oq',
    'seats': 3,
  },
};
