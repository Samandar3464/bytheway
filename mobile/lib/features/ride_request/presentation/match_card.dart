import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/photo/user_avatar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/icon_line.dart';
import '../../../core/widgets/price_tag.dart';
import '../../../l10n/app_localizations.dart';
import '../../feedback/presentation/rating_line.dart';
import '../../offer/presentation/driver_place_screen.dart';
import '../../offer/presentation/propose_price.dart';
import '../../offer/presentation/request_buttons.dart';
import '../domain/trip_match.dart';
import 'ride_request_view_models.dart';

/// E'longa mos haydovchi.
class MatchCard extends ConsumerWidget {
  const MatchCard({required this.requestId, required this.match, super.key});

  final String requestId;
  final TripMatch match;

  Future<void> _sendRequest(BuildContext context, WidgetRef ref) =>
      proposePrice(
        context,
        ref,
        tripId: match.tripId,
        rideRequestId: requestId,
        listedPrice: match.pricePerPerson,
      );

  Future<void> _showDriver(BuildContext context, WidgetRef ref) async {
    final wantsToSend = await DriverPlaceScreen.open(
      context,
      driverName: match.driverName,
      source: matchedDriverPlaceProvider((
        requestId: requestId,
        tripId: match.tripId,
      )),
      canSendRequest: true,
    );
    if (wantsToSend && context.mounted) await _sendRequest(context, ref);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return AppCard(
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
        RequestButtons(
          onShowMap: () => _showDriver(context, ref),
          onSend: () => _sendRequest(context, ref),
        ),
      ],
    );
  }
}
