import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/map/live_car.dart';
import '../../../core/network/server_clock.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/icon_line.dart';
import '../../../l10n/app_localizations.dart';
import '../data/api_booking_repository.dart';
import '../domain/approach.dart';

/// Haydovchi har necha soniyada yangi joyini yuboradi, matn ham shunga mos.
final approachProvider = FutureProvider.autoDispose.family<Approach, String>((
  ref,
  bookingId,
) {
  return followCar(
    ref,
    ref.watch(bookingRepositoryProvider).loadApproach(bookingId),
  );
});

/// "Haydovchi 2,2 km uzoqda, taxminan 5 daqiqa".
class ApproachLine extends ConsumerWidget {
  const ApproachLine({required this.bookingId, super.key});

  final String bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(serverClockProvider).now();
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.medium,
        vertical: AppSpacing.small,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.field),
      ),
      child: IconLine(
        icon: Icons.directions_car_outlined,
        text: switch (ref.watch(approachProvider(bookingId))) {
          AsyncValue(value: final approach?) => _text(l10n, approach, now),
          AsyncValue(hasError: true) => l10n.driverPlaceUnknown,
          _ => l10n.driverPlaceLoading,
        },
      ),
    );
  }

  String _text(AppLocalizations l10n, Approach approach, DateTime now) =>
      switch (approach) {
        Approach(:final updatedAt?) when isCarSignalLost(updatedAt, now) =>
          l10n.driverSignalLost(formatTime(updatedAt)),
        Approach(state: ApproachState.arrived) => l10n.driverArrived,
        Approach(:final distanceMeters?, :final minutes?) =>
          l10n.driverApproaching(distanceMeters / 1000, minutes),
        _ => l10n.driverNotStarted,
      };
}
