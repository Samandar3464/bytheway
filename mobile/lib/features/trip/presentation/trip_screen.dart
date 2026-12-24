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
import '../../../core/widgets/section_title.dart';
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import '../../booking/domain/booking.dart';
import '../../booking/presentation/bookings_view_model.dart';
import '../../offer/domain/offer.dart';
import '../../offer/presentation/offer_card.dart';
import '../../offer/presentation/offers_view_model.dart';
import '../domain/trip.dart';
import 'ride_card.dart';
import 'trip_status_badge.dart';
import 'trip_view_models.dart';

/// Haydovchining bitta safari: takliflar, kelishilgan yo'lovchilar, boshlash va
/// yakunlash.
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
        Expanded(child: _OffersAndRides(trip: trip)),
      ],
    );
  }
}

/// Javob kutayotgan takliflar va qabul qilinganlari, ya'ni kelishilgan
/// yo'lovchilar.
class _OffersAndRides extends ConsumerWidget {
  const _OffersAndRides({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final offersOfTrip = tripOffersProvider(trip.id);
    final bookings = ref.watch(bookingsProvider);
    return AsyncView(
      value: ref.watch(offersOfTrip),
      onRetry: () => ref.invalidate(offersOfTrip),
      builder: (offers) => AsyncView(
        value: bookings,
        onRetry: () => ref.invalidate(bookingsProvider),
        builder: (bookings) {
          final pending = offers.where(
            (offer) => offer.status == OfferStatus.pending,
          );
          final rides = _ridesOf(bookings);
          final onTheWay = trip.status == TripStatus.active;
          final next = onTheWay ? _nextPickup(rides) : null;
          return RefreshableList(
            empty: StateMessage(icon: Icons.hail, title: l10n.noTripOffers),
            onRefresh: () => Future.wait([
              ref.refresh(offersOfTrip.future),
              ref.refresh(bookingsProvider.future),
            ]),
            children: [
              if (pending.isNotEmpty) SectionTitle(l10n.offers),
              for (final offer in pending) OfferCard(offer: offer),
              if (rides.isNotEmpty) SectionTitle(l10n.agreedPassengers),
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
