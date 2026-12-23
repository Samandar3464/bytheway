import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/formats.dart';
import '../../../l10n/app_localizations.dart';
import '../data/api_booking_repository.dart';
import '../domain/approach.dart';

const _refreshEvery = Duration(seconds: 10);

/// Haydovchi har necha soniyada yangi joyini yuboradi, matn ham shunga mos.
final _approachProvider = FutureProvider.autoDispose.family<Approach, String>((
  ref,
  bookingId,
) {
  final timer = Timer(_refreshEvery, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return ref.watch(bookingRepositoryProvider).loadApproach(bookingId);
});

/// "Haydovchi 2,2 km uzoqda, taxminan 5 daqiqa".
class ApproachLine extends ConsumerWidget {
  const ApproachLine({required this.bookingId, super.key});

  /// Shundan beri xabar kelmasa, masofa ishonchsiz.
  static const _stale = Duration(minutes: 1);

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final approach = ref.watch(_approachProvider(bookingId)).value;
    return ListTile(
      leading: const Icon(Icons.directions_car),
      title: Text(_text(AppLocalizations.of(context), approach)),
    );
  }

  String _text(AppLocalizations l10n, Approach? approach) => switch (approach) {
    Approach(state: ApproachState.arrived) => l10n.driverArrived,
    Approach(:final updatedAt?)
        when DateTime.now().difference(updatedAt) > _stale =>
      l10n.driverSignalLost(formatTime(updatedAt)),
    Approach(:final distanceMeters?, :final minutes?) => l10n.driverApproaching(
      distanceMeters / 1000,
      minutes,
    ),
    _ => l10n.driverNotStarted,
  };
}
