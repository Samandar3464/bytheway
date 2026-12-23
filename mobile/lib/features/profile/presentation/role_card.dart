import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/role/role_controller.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/icon_line.dart';
import '../../../l10n/app_localizations.dart';
import '../../driver/domain/driver_verification.dart';
import '../../driver/presentation/driver_view_model.dart';

/// Rolni almashtirish. Haydovchida mashinasi va arizasining holati ham turadi.
class RoleCard extends ConsumerWidget {
  const RoleCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final role = ref.watch(roleProvider);
    return AppCard(
      children: [
        Text(l10n.roleQuestion, style: Theme.of(context).textTheme.labelMedium),
        SegmentedButton<Role>(
          showSelectedIcon: false,
          style: SegmentedButton.styleFrom(
            selectedBackgroundColor: colors.primaryContainer,
            selectedForegroundColor: colors.onPrimaryContainer,
          ),
          segments: [
            ButtonSegment(
              value: Role.passenger,
              icon: const Icon(Icons.hail),
              label: Text(l10n.passenger),
            ),
            ButtonSegment(
              value: Role.driver,
              icon: const Icon(Icons.directions_car_outlined),
              label: Text(l10n.driver),
            ),
          ],
          selected: {role},
          onSelectionChanged: (chosen) =>
              unawaited(ref.read(roleProvider.notifier).choose(chosen.single)),
        ),
        if (role == Role.driver) const _VehicleLine(),
      ],
    );
  }
}

/// Ariza yuklanmasa ham profil ishlayveradi.
class _VehicleLine extends ConsumerWidget {
  const _VehicleLine();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final verification = ref.watch(driverProvider);
    if (!verification.hasValue) return const SizedBox.shrink();
    final application = verification.value;
    final vehicle = application?.vehicle;
    final status = switch (application?.status) {
      VerificationStatus.approved => null,
      VerificationStatus.pending => l10n.statusPending,
      VerificationStatus.rejected => l10n.statusRejected,
      null => l10n.becomeDriver,
    };
    return InkWell(
      onTap: () => context.push(Routes.driver),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.small),
        child: IconLine(
          icon: Icons.directions_car_outlined,
          text: [
            ?status,
            if (vehicle != null) '${vehicle.model} · ${vehicle.plate}',
          ].join('\n'),
          trailing: const Icon(Icons.chevron_right),
        ),
      ),
    );
  }
}
