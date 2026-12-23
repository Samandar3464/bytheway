import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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
import '../domain/trip_match.dart';
import 'ride_request_view_models.dart';

/// E'longa mos haydovchilar.
class MatchesScreen extends ConsumerWidget {
  const MatchesScreen({required this.requestId, super.key});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final matches = matchesProvider(requestId);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.matchingDrivers)),
      body: AsyncView(
        value: ref.watch(matches),
        onRetry: () => ref.invalidate(matches),
        builder: (trips) => RefreshableList(
          empty: StateMessage(
            icon: Icons.search_off,
            title: l10n.noMatches,
            hint: l10n.pullToRefresh,
          ),
          onRefresh: () => ref.refresh(matches.future),
          children: [
            for (final trip in trips)
              _MatchCard(requestId: requestId, match: trip),
          ],
        ),
      ),
    );
  }
}

class _MatchCard extends ConsumerWidget {
  const _MatchCard({required this.requestId, required this.match});

  final String requestId;
  final TripMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return AppCard(
      onTap: () => proposePrice(
        context,
        ref,
        tripId: match.tripId,
        rideRequestId: requestId,
        listedPrice: match.pricePerPerson,
      ),
      children: [
        CardHeader(
          leading: UserAvatar(
            name: match.driverName,
            photoId: match.driverPhotoId,
          ),
          title: match.driverName,
          price: PriceTag(match.pricePerPerson),
          details: [
            RatingLine(
              match.driverRating,
              details: [
                '${match.vehicleModel}, ${match.vehicleColor}',
                l10n.seatsCount(match.seats),
              ],
            ),
          ],
        ),
        const Divider(),
        IconLine(
          icon: Icons.schedule,
          text: l10n.pickupTime(formatTime(match.pickupAt)),
          style: theme.textTheme.labelMedium,
          trailing: Icon(Icons.local_offer_outlined, size: 20, color: muted),
        ),
        IconLine(
          icon: Icons.directions_walk,
          iconColor: muted,
          text: l10n.walkDistance(
            match.pickupDistanceMeters,
            match.dropoffDistanceMeters,
          ),
          style: theme.textTheme.bodyMedium!.copyWith(color: muted),
        ),
      ],
    );
  }
}
