import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/config.dart';
import 'live_signal.dart';

class LiveUnauthorized implements Exception {
  const LiveUnauthorized();
}

/// Server bilan ochiq ulanish. Oqim tugasa, ulanish uzilgan bo'ladi.
abstract interface class LiveChannel {
  /// Token eskirgan bo'lsa [LiveUnauthorized] beradi.
  Future<Stream<LiveSignal>> connect(String accessToken);
}

class WebSocketLiveChannel implements LiveChannel {
  const WebSocketLiveChannel(this._url);

  /// Mobil tarmoq jim ulanishni uzib qo'yadi, uzilganini ham shu bildiradi.
  static const _pingInterval = Duration(seconds: 30);
  static const _connectTimeout = Duration(seconds: 10);

  final Uri _url;

  @override
  Future<Stream<LiveSignal>> connect(String accessToken) async {
    final client = HttpClient()..connectionTimeout = _connectTimeout;
    try {
      final socket = await WebSocket.connect(
        _url.toString(),
        headers: {'Authorization': 'Bearer $accessToken'},
        customClient: client,
      );
      socket.pingInterval = _pingInterval;
      return socket.map(_parse).where((signal) => signal != null).cast();
    } on WebSocketException catch (error) {
      if (error.httpStatusCode == HttpStatus.unauthorized) {
        throw const LiveUnauthorized();
      }
      rethrow;
    }
  }

  static LiveSignal? _parse(Object? message) => LiveSignal.of(
    (jsonDecode(message! as String) as Map<String, dynamic>)['type'],
  );
}

final liveChannelProvider = Provider<LiveChannel>((ref) {
  final api = Uri.parse(AppConfig.apiUrl);
  final scheme = api.scheme == 'https' ? 'wss' : 'ws';
  return WebSocketLiveChannel(api.replace(scheme: scheme, path: '/ws'));
});
