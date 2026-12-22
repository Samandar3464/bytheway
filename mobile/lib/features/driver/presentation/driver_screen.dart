import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/async_view.dart';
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (icon, text) = switch (verification.status) {
      VerificationStatus.pending => (Icons.hourglass_top, l10n.statusPending),
      VerificationStatus.approved => (Icons.verified, l10n.statusApproved),
      VerificationStatus.rejected => (
        Icons.error_outline,
        l10n.statusRejected(verification.rejectionReason ?? ''),
      ),
    };
    final vehicle = verification.vehicle;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.medium),
      child: Card(
        child: ListTile(
          leading: Icon(icon),
          title: Text(text),
          subtitle: Text('${vehicle.model}, ${vehicle.plate}'),
        ),
      ),
    );
  }
}
