import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../l10n/app_localizations.dart';
import '../../driver/domain/driver_verification.dart';
import '../../driver/presentation/driver_view_model.dart';
import '../domain/trip.dart';
import 'trip_view_models.dart';

/// Haydovchi bo'limi. Tasdiqlanmagan odamga e'lon o'rniga ariza ko'rinadi.
class TripsScreen extends ConsumerWidget {
  const TripsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final verification = ref.watch(driverProvider);
    final approved = verification.value?.status == VerificationStatus.approved;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.myTrips)),
      floatingActionButton: approved
          ? FloatingActionButton.extended(
              heroTag: null, // bo'limlar birga ochiq turadi, teglar to'qnashadi
              icon: const Icon(Icons.add),
              label: Text(l10n.publishTrip),
              onPressed: () => context.push(Routes.newTrip),
            )
          : null,
      body: AsyncView(
        value: verification,
        onRetry: () => ref.invalidate(driverProvider),
        builder: (_) => approved ? const _TripList() : const _BecomeDriver(),
      ),
    );
  }
}

class _BecomeDriver extends StatelessWidget {
  const _BecomeDriver();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.medium,
        children: [
          Text(l10n.driverApprovalNeeded, textAlign: TextAlign.center),
          FilledButton(
            onPressed: () => context.push(Routes.driver),
            child: Text(l10n.driverApplication),
          ),
        ],
      ),
    );
  }
}

class _TripList extends ConsumerWidget {
  const _TripList();

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    value: ref.watch(tripsProvider),
    onRetry: () => ref.invalidate(tripsProvider),
    builder: (trips) => RefreshableList(
      emptyText: AppLocalizations.of(context).noTrips,
      onRefresh: () => ref.refresh(tripsProvider.future),
      children: [for (final trip in trips) _TripCard(trip: trip)],
    ),
  );
}

class _TripCard extends ConsumerWidget {
  const _TripCard({required this.trip});

  final Trip trip;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    try {
      await ref.read(tripsProvider.notifier).cancel(trip.id);
    } on Exception catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final status = switch (trip.status) {
      TripStatus.planned => l10n.tripPlanned,
      TripStatus.active => l10n.tripActive,
      TripStatus.completed => l10n.tripCompleted,
      TripStatus.cancelled => l10n.cancelled,
    };
    final open =
        trip.status == TripStatus.planned || trip.status == TripStatus.active;
    return Card(
      child: ListTile(
        title: Text(
          '${formatTime(trip.departAt)} · '
          '${formatPrice(l10n, trip.pricePerPerson)}',
        ),
        subtitle: Text(
          '$status · ${l10n.seatsCount(trip.seats)} · '
          '${l10n.radiusValue(trip.radiusKm)}',
        ),
        onTap: open ? () => context.push(Routes.passengers(trip.id)) : null,
        trailing: trip.status == TripStatus.planned
            ? TextButton(
                onPressed: () => _cancel(context, ref),
                child: Text(l10n.cancel),
              )
            : null,
      ),
    );
  }
}
