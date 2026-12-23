import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/icon_line.dart';
import 'geo_point.dart';
import 'map_service.dart';
import 'navigator_link.dart';
import 'open_in_maps_button.dart';

/// Yo'lovchini qayerdan olib, qayerda tushirish kerakligi xaritada.
class RidePointsScreen extends ConsumerWidget {
  const RidePointsScreen({
    required this.title,
    required this.pickup,
    required this.dropoff,
    super.key,
  });

  final String title;
  final GeoPoint pickup;
  final GeoPoint dropoff;

  /// Odam shu yerda narx taklif qilmoqchi bo'lsa, `true`.
  static Future<bool> open(
    BuildContext context, {
    required String title,
    required GeoPoint pickup,
    required GeoPoint dropoff,
  }) async =>
      await Navigator.of(context, rootNavigator: true).push<bool>(
        MaterialPageRoute(
          builder: (_) =>
              RidePointsScreen(title: title, pickup: pickup, dropoff: dropoff),
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
                  child: ref
                      .watch(mapServiceProvider)
                      .ridePoints(pickup: pickup, dropoff: dropoff),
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
                  FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: Text(l10n.offerPrice),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
