import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/photo/user_avatar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/icon_line.dart';
import '../../../core/widgets/price_tag.dart';
import '../../../l10n/app_localizations.dart';
import '../../feedback/presentation/rating_line.dart';
import '../../offer/presentation/propose_price.dart';
import '../domain/trip_match.dart';

/// E'longa mos haydovchi. Bosilsa, unga narx taklif qilinadi.
class MatchCard extends ConsumerWidget {
  const MatchCard({required this.requestId, required this.match, super.key});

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
