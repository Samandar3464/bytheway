import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/icon_line.dart';
import 'geo_point.dart';
import 'map_usage.dart';
import 'navigator_link.dart';
import 'open_in_maps_button.dart';

/// Yo'lovchini qayerdan olib, qayerda tushirish kerakligi xaritada.
class RidePointsScreen extends StatelessWidget {
  const RidePointsScreen({
    required this.title,
    required this.pickup,
    required this.dropoff,
    this.canSendRequest = false,
    super.key,
  });

  final String title;
  final GeoPoint pickup;
  final GeoPoint dropoff;
  final bool canSendRequest;

  /// Odam shu yerda so'rov yubormoqchi bo'lsa, `true`.
  static Future<bool> open(
    BuildContext context, {
    required String title,
    required GeoPoint pickup,
    required GeoPoint dropoff,
    bool canSendRequest = false,
  }) async =>
      await Navigator.of(context, rootNavigator: true).push<bool>(
        MaterialPageRoute(
          builder: (_) => RidePointsScreen(
            title: title,
            pickup: pickup,
            dropoff: dropoff,
            canSendRequest: canSendRequest,
          ),
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: TrackedMap(
                    builder: (map) =>
                        map.ridePoints(pickup: pickup, dropoff: dropoff),
                  ),
                ),
                Positioned(
                  top: AppSpacing.small,
                  left: AppSpacing.small,
                  child: OpenInMapsButton(
                    link: () => yandexMapsRouteLink(pickup, dropoff),
                  ),
                ),
              ],
            ),
          ),
          // Izoh va tugma xaritadan tashqarida: Yandex logotipi yopilmaydi.
          ColoredBox(
            color: colors.card,
            child: SafeArea(
              minimum: const EdgeInsets.all(AppSpacing.medium),
              child: Column(
                spacing: AppSpacing.cardGap,
                children: [
                  IconLine(
                    icon: Icons.place,
                    iconColor: colors.primary,
                    text: l10n.passengerPickup,
                  ),
                  IconLine(
                    icon: Icons.place,
                    iconColor: colors.star,
                    text: l10n.passengerDropoff,
                  ),
                  if (canSendRequest)
                    FilledButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: Text(l10n.sendRequest),
                    ),
                  const MapTermsLink(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
