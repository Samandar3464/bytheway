import 'dart:async';
import 'dart:math';

import '../session/session_controller.dart';
import 'live_channel.dart';
import 'live_signal.dart';

/// Ulanishni ushlab turadi: uzilsa, borgan sari uzunroq kutib qayta ulanadi.
class LiveConnection {
  LiveConnection({
    required this.channel,
    required this.session,
    required this.onConnected,
    required this.onSignal,
  });

  static const _firstDelay = Duration(seconds: 1);
  static const _longestDelay = Duration(seconds: 30);

  final LiveChannel channel;
  final SessionController Function() session;

  /// Uzilgan paytdagi signallar yo'qoladi, shuning uchun holat qayta olinadi.
  final void Function() onConnected;
  final void Function(LiveSignal signal) onSignal;

  StreamSubscription<LiveSignal>? _signals;
  Timer? _retry;
  int _failures = 0;
  int _attempt = 0;

  void open() {
    close();
    unawaited(_connect(_attempt));
  }

  void close() {
    _attempt++; // yakunlanmagan ulanish urinishi endi hisobga olinmaydi
    _failures = 0;
    _retry?.cancel();
    unawaited(_signals?.cancel());
    _signals = null;
  }

  Future<void> _connect(int attempt) async {
    try {
      final signals = await _authorized();
      if (attempt != _attempt) {
        unawaited(signals?.listen((_) {}).cancel());
        return;
      }
      if (signals == null) return; // sessiya tugagan
      _failures = 0;
      _signals = signals.listen(
        onSignal,
        onError: (_) {}, // xatodan keyin oqim tugaydi va qayta ulanadi
        onDone: () => _reconnect(attempt),
      );
      onConnected();
    } on Exception {
      _reconnect(attempt);
    }
  }

  Future<Stream<LiveSignal>?> _authorized() async {
    final token = (await session().current())?.accessToken;
    if (token == null) return null;
    if (token.isNotEmpty) {
      try {
        return await channel.connect(token);
      } on LiveUnauthorized {
        // Token eskirgan, pastda yangilanadi
      }
    }
    final renewed = await session().refresh();
    return renewed == null ? null : channel.connect(renewed.accessToken);
  }

  void _reconnect(int attempt) {
    if (attempt != _attempt) return;
    final delay = _firstDelay * pow(2, min(_failures, 5)).toInt();
    _failures++;
    _retry = Timer(
      delay < _longestDelay ? delay : _longestDelay,
      () => unawaited(_connect(attempt)),
    );
  }
}
