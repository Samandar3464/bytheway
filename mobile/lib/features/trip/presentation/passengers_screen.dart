import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/map/ride_points_screen.dart';
import '../../../core/photo/user_avatar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/icon_line.dart';
import '../../../core/widgets/price_tag.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import '../../feedback/presentation/rating_line.dart';
import '../../offer/presentation/propose_price.dart';
import '../domain/passenger_match.dart';
import 'trip_view_models.dart';

/// Safar yo'lidagi yo'lovchilar.
class PassengersScreen extends ConsumerWidget {
  const PassengersScreen({required this.tripId, super.key});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final passengers = passengersProvider(tripId);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.matchingPassengers)),
      body: AsyncView(
        value: ref.watch(passengers),
        onRetry: () => ref.invalidate(passengers),
        builder: (found) => RefreshableList(
          empty: StateMessage(
            icon: Icons.person_search,
            title: l10n.noPassengers,
            hint: l10n.pullToRefresh,
          ),
          onRefresh: () => ref.refresh(passengers.future),
          children: [
            for (final match in found)
              _PassengerCard(tripId: tripId, match: match),
          ],
        ),
      ),
    );
  }
}

class _PassengerCard extends ConsumerWidget {
  const _PassengerCard({required this.tripId, required this.match});

  final String tripId;
  final PassengerMatch match;

  Future<void> _offer(BuildContext context, WidgetRef ref) => proposePrice(
    context,
    ref,
    tripId: tripId,
    rideRequestId: match.rideRequestId,
    listedPrice: match.pricePerPerson,
  );

  Future<void> _showPoints(BuildContext context, WidgetRef ref) async {
    final wantsToOffer = await RidePointsScreen.open(
      context,
      title: match.passengerName,
      pickup: match.pickup,
      dropoff: match.dropoff,
    );
    if (wantsToOffer && context.mounted) await _offer(context, ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final extra = match.extraDistanceMeters;
    return AppCard(
      onTap: () => _offer(context, ref),
      children: [
        CardHeader(
          leading: UserAvatar(
            name: match.passengerName,
            photoId: match.passengerPhotoId,
          ),
          title: match.passengerName,
          price: PriceTag(match.pricePerPerson),
          details: [
            RatingLine(
              match.passengerRating,
              details: [l10n.peopleCount(match.partySize)],
            ),
            Text(
              formatTime(match.pickupAt),
              style: theme.textTheme.labelMedium!.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
        const Divider(),
        IconLine(
          icon: Icons.alt_route,
          iconColor: muted,
          text: extra == null
              ? l10n.extraDistanceUnknown
              : l10n.extraDistance(extra / 1000),
          style: theme.textTheme.bodyMedium!.copyWith(color: muted),
          trailing: Icon(Icons.local_offer_outlined, size: 20, color: muted),
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.map_outlined),
          label: Text(l10n.showOnMap),
          onPressed: () => _showPoints(context, ref),
        ),
      ],
    );
  }
}
