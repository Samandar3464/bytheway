import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/live/live_signal.dart';
import '../core/network/api_exception.dart';
import '../core/push/push_api.dart';
import '../core/push/push_channel.dart';
import '../core/session/session_controller.dart';
import 'router.dart';
import 'signal_routes.dart';

/// Kirgan foydalanuvchining telefonini push uchun ro'yxatdan o'tkazadi va
/// bosilgan bildirishnomaning bo'limini ochadi.
class PushUpdates extends ConsumerStatefulWidget {
  const PushUpdates({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PushUpdates> createState() => _PushUpdatesState();
}

class _PushUpdatesState extends ConsumerState<PushUpdates> {
  late final PushChannel _channel = ref.read(pushChannelProvider);
  late final AppLifecycleListener _lifecycle;
  bool _signedIn = false;
  bool _registered = false;

  /// Chiqib, darrov qayta kirilganda amallar tartibi almashib qolmasin.
  Future<void> _queue = Future.value();

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _retryRegistration);
    ref.listenManual(
      // Sessiya o'qilguncha `null`: bu hali "chiqilgan" degani emas.
      sessionProvider.select(
        (session) => session.isLoading ? null : session.value != null,
      ),
      (_, signedIn) => _onSession(signedIn),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _onSession(bool? signedIn) {
    if (signedIn == null) return;
    _signedIn = signedIn;
    _registered = false;
    signedIn ? _start() : _enqueue(_channel.stop);
  }

  /// Birinchi urinishda internet bo'lmagan bo'lishi mumkin.
  void _retryRegistration() {
    if (_signedIn && !_registered) _start();
  }

  void _start() => _enqueue(() async {
    if (!_signedIn || _registered) return;
    await _channel.start(onRegistered: _register, onOpened: _open);
  });

  void _enqueue(Future<void> Function() action) =>
      _queue = _queue.then((_) => action());

  Future<void> _register(String installationId) async {
    if (!mounted || !_signedIn) return;
    try {
      await ref.read(pushApiProvider).register(installationId);
      _registered = _signedIn;
    } on ApiException {
      // Ilovaga keyingi qaytishda qayta uriniladi.
    }
  }

  void _open(LiveSignal signal) {
    final route = routeOf(signal);
    if (!mounted || !_signedIn || route == null) return;
    ref.read(routerProvider).go(route);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
