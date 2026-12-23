import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/vehicle_text.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/driver_verification.dart';
import 'driver_form.dart';
import 'driver_view_model.dart';

class DriverScreen extends ConsumerWidget {
  const DriverScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.driverApplication)),
      body: AsyncView(
        value: ref.watch(driverProvider),
        onRetry: () => ref.invalidate(driverProvider),
        builder: (verification) => ListView(
          padding: const EdgeInsets.all(AppSpacing.medium),
          children: [
            if (verification != null) _StatusCard(verification: verification),
            if (verification == null ||
                verification.status == VerificationStatus.rejected)
              DriverForm(vehicle: verification?.vehicle),
          ],
        ),
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.verification});

  final DriverVerification verification;

  static const _iconRadius = 24.0;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final (icon, text, background, foreground) = switch (verification.status) {
      VerificationStatus.pending => (
        Icons.hourglass_top,
        l10n.statusPending,
        colors.price,
        colors.onPrice,
      ),
      VerificationStatus.approved => (
        Icons.check_circle_outline,
        l10n.statusApproved,
        colors.success,
        colors.onSuccess,
      ),
      VerificationStatus.rejected => (
        Icons.error_outline,
        l10n.statusRejected,
        colors.errorContainer,
        colors.onErrorContainer,
      ),
    };
    final vehicle = verification.vehicle;
    final reason = verification.rejectionReason;
    final details = theme.textTheme.bodyMedium!.copyWith(
      color: colors.onSurfaceVariant,
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.medium),
      child: AppCard(
        children: [
          Row(
            spacing: AppSpacing.medium,
            children: [
              CircleAvatar(
                radius: _iconRadius,
                backgroundColor: background,
                foregroundColor: foreground,
                child: Icon(icon),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.tiny,
                  children: [
                    Text(text, style: theme.textTheme.titleLarge),
                    if (reason != null)
                      Text(l10n.rejectionReason(reason), style: details),
                    VehicleText(
                      description: vehicle.model,
                      plate: vehicle.plate,
                      style: details,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
