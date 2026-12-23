import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../live/live_signal.dart';
import 'firebase_push_channel.dart';

/// Ilova yopiq turganda xabar keladigan yo'l. Ishlamasa, ilova xatosiz davom
/// etadi: o'zgarish ilova ochilganda ko'rinadi.
abstract interface class PushChannel {
  /// Bildirishnomaga ruxsat so'raydi va shu telefonni ro'yxatdan o'tkazadi.
  /// [onRegistered] telefonning push manzilini, [onOpened] foydalanuvchi
  /// bosgan bildirishnomani beradi.
  Future<void> start({
    required void Function(String installationId) onRegistered,
    required void Function(LiveSignal signal) onOpened,
  });

  /// Chiqilgan hisobning xabarlari bu telefonga boshqa kelmaydi.
  Future<void> stop();
}

final pushChannelProvider = Provider<PushChannel>((_) => FirebasePushChannel());
