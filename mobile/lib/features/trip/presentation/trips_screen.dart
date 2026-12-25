import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/map/place_line.dart';
import '../../../core/map/ride_points_screen.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/button_styles.dart';
import '../../../core/widgets/confirm_cancel.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/price_tag.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/state_message.dart';
import '../../../core/widgets/templates_button.dart';
import '../../../l10n/app_localizations.dart';
import '../../driver/domain/driver_verification.dart';
import '../../driver/presentation/driver_view_model.dart';
import '../domain/trip.dart';
import 'trip_status_badge.dart';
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
      appBar: AppBar(
        title: Text(
          l10n.myTrips,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        actions: [
          if (approved)
            TemplatesButton(onPressed: () => context.push(Routes.savedRoutes)),
        ],
      ),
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
        builder: (_) => approved
            ? const _TripList()
            : StateMessage(
                icon: Icons.verified_user_outlined,
                title: l10n.driverApprovalNeeded,
                action: FilledButton(
                  onPressed: () => context.push(Routes.driver),
                  child: Text(l10n.driverApplication),
                ),
              ),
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
      empty: StateMessage(
        icon: Icons.directions_car_outlined,
        title: AppLocalizations.of(context).noTrips,
      ),
      onRefresh: () => ref.refresh(tripsProvider.future),
      children: [for (final trip in trips) _TripCard(trip: trip)],
    ),
  );
}

class _TripCard extends ConsumerWidget {
  const _TripCard({required this.trip});

  final Trip trip;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await confirmCancel(
      context,
      question: l10n.cancelTripQuestion,
      hint: l10n.cancelTripHint,
    );
    if (!confirmed || !context.mounted) return;
    try {
      await ref.read(tripsProvider.notifier).cancel(trip.id);
    } on Exception catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final active = trip.status == TripStatus.active;
    void open() => context.push(Routes.trip(trip.id));
    return AppCard(
      onTap: trip.status == TripStatus.cancelled ? null : open,
      highlighted: active,
      faded: trip.status == TripStatus.cancelled,
      children: [
        CardHeader(
          title: formatTime(trip.departAt),
          price: PriceTag(trip.pricePerPerson, active: trip.isOpen),
          details: [
            tripStatusBadge(l10n, trip.status),
            Text(
              '${l10n.seatsCount(trip.seats)} · '
              '${l10n.radiusValue(trip.radiusKm)}',
            ),
          ],
        ),
        PlaceLine(trip.start),
        PlaceLine(trip.end, isDestination: true),
        if (trip.isOpen)
          CardFooter(
            children: [
              OutlinedButton(
                onPressed: () => RidePointsScreen.open(
                  context,
                  title: l10n.trip,
                  pickup: trip.start,
                  dropoff: trip.end,
                  isMine: true,
                ),
                child: Text(l10n.showOnMap),
              ),
              if (active)
                FilledButton(
                  style: ButtonStyles.compact(context),
                  onPressed: open,
                  child: Text(l10n.openTrip),
                )
              else
                OutlinedButton(
                  style: ButtonStyles.danger(context),
                  onPressed: () => _cancel(context, ref),
                  child: Text(l10n.cancel),
                ),
            ],
          ),
      ],
    );
  }
}
