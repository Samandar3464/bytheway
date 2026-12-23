import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../app/theme.dart';
import '../../../core/location/location_source.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/price_tag.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import '../../booking/domain/booking.dart';
import '../../booking/presentation/bookings_view_model.dart';
import '../domain/trip.dart';
import 'ride_card.dart';
import 'trip_status_badge.dart';
import 'trip_view_models.dart';

/// Haydovchining bitta safari: boshlash, yo'lovchilarni belgilash, yakunlash.
class TripScreen extends ConsumerWidget {
  const TripScreen({required this.tripId, super.key});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.trip)),
      body: AsyncView(
        value: ref.watch(tripsProvider),
        onRetry: () => ref.invalidate(tripsProvider),
        builder: (trips) {
          final trip = trips.where((trip) => trip.id == tripId).firstOrNull;
          return trip == null
              ? Center(child: Text(l10n.errorListingClosed))
              : _TripBody(trip: trip);
        },
      ),
    );
  }
}

class _TripBody extends ConsumerWidget {
  const _TripBody({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.medium,
            AppSpacing.medium,
            AppSpacing.medium,
            0,
          ),
          child: AppCard(
            children: [
              CardHeader(
                title: formatTime(trip.departAt),
                price: PriceTag(trip.pricePerPerson, active: trip.isOpen),
                details: [tripStatusBadge(l10n, trip.status)],
              ),
              if (trip.isOpen) _TripActions(trip: trip),
            ],
          ),
        ),
        Expanded(
          child: AsyncView(
            value: ref.watch(bookingsProvider),
            onRetry: () => ref.invalidate(bookingsProvider),
            builder: (bookings) {
              final rides = _ridesOf(bookings);
              final onTheWay = trip.status == TripStatus.active;
              final next = onTheWay ? _nextPickup(rides) : null;
              return RefreshableList(
                empty: StateMessage(
                  icon: Icons.hail,
                  title: l10n.noTripPassengers,
                ),
                onRefresh: () => ref.refresh(bookingsProvider.future),
                children: [
                  for (final ride in rides)
                    RideCard(
                      booking: ride,
                      onTheWay: onTheWay,
                      isNext: ride == next,
                    ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Booking? _nextPickup(List<Booking> rides) =>
      rides.where((ride) => ride.status == BookingStatus.accepted).firstOrNull;

  /// Yo'l bo'yicha tartibda, bekor qilinganlarsiz.
  List<Booking> _ridesOf(List<Booking> bookings) => [
    for (final booking in bookings)
      if (booking.tripId == trip.id &&
          booking.iAmDriver &&
          booking.status != BookingStatus.cancelled)
        booking,
  ]..sort((first, second) => first.pickupAt.compareTo(second.pickupAt));
}

class _TripActions extends ConsumerStatefulWidget {
  const _TripActions({required this.trip});

  final Trip trip;

  @override
  ConsumerState<_TripActions> createState() => _TripActionsState();
}

class _TripActionsState extends ConsumerState<_TripActions> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
    } on Exception catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _start() async {
    final allowed = await ref.read(locationSourceProvider).ensureAllowed();
    if (!mounted) return;
    if (!allowed) {
      showMessage(context, AppLocalizations.of(context).locationRequired);
      return;
    }
    await ref.read(tripsProvider.notifier).start(widget.trip.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trips = ref.read(tripsProvider.notifier);
    final id = widget.trip.id;
    final active = widget.trip.status == TripStatus.active;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.cardGap,
      children: [
        FilledButton(
          onPressed: _busy
              ? null
              : () => _run(active ? () => trips.complete(id) : _start),
          child: Text(active ? l10n.completeTrip : l10n.startTrip),
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.hail),
          label: Text(l10n.matchingPassengers),
          onPressed: () => context.push(Routes.passengers(id)),
        ),
      ],
    );
  }
}
