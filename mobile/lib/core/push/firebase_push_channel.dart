import 'dart:async';
import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../live/live_signal.dart';
import 'push_channel.dart';

class FirebasePushChannel implements PushChannel {
  final _subscriptions = <StreamSubscription<Object?>>[];

  @override
  Future<void> start({
    required void Function(String installationId) onRegistered,
    required void Function(LiveSignal signal) onOpened,
  }) => _attempt((messaging) async {
    void open(RemoteMessage? message) {
      final signal = LiveSignal.of(message?.data['type']);
      if (signal != null) onOpened(signal);
    }

    await _cancelSubscriptions();
    _subscriptions
      ..add(messaging.onRegistered.listen(onRegistered))
      ..add(FirebaseMessaging.onMessageOpenedApp.listen(open));
    open(await messaging.getInitialMessage());
    await messaging.requestPermission();
    await messaging.register();
  });

  @override
  Future<void> stop() => _attempt((messaging) async {
    await _cancelSubscriptions();
    await messaging.unregister();
  });

  /// google-services.json qo'yilmagan yoki internet yo'q bo'lsa, push o'chiq
  /// qoladi. Keyingi ochilishda qayta uriniladi.
  Future<void> _attempt(
    Future<void> Function(FirebaseMessaging messaging) action,
  ) async {
    try {
      if (Firebase.apps.isEmpty) await Firebase.initializeApp();
      await action(FirebaseMessaging.instance);
    } on Exception catch (error) {
      log('Push ishlamadi: ${error.runtimeType}', name: 'push');
    }
  }

  Future<void> _cancelSubscriptions() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
  }
}
