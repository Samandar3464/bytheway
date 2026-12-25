import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/map/live_car.dart';
import '../../../core/map/live_car_map.dart';
import '../../../core/map/place_name.dart';
import '../../../core/network/server_clock.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/icon_line.dart';
import '../../../l10n/app_localizations.dart';
import '../../trip/domain/driver_place.dart';

typedef DriverPlaceSource = ProviderBase<AsyncValue<DriverNearPickup>>;

/// Haydovchi qayerda ekani, yo'lovchi so'rov yuborish yoki javob berishdan
/// oldin ko'radi. Mashina harakatda bo'lishi mumkin, shuning uchun Yandex emas.
class DriverPlaceScreen extends ConsumerWidget {
  const DriverPlaceScreen({
    required this.driverName,
    required this.source,
    required this.canSendRequest,
    super.key,
  });

  final String driverName;
  final DriverPlaceSource source;
  final bool canSendRequest;

  /// Odam shu yerda so'rov yubormoqchi bo'lsa, `true`.
  static Future<bool> open(
    BuildContext context, {
    required String driverName,
    required DriverPlaceSource source,
    bool canSendRequest = false,
  }) async =>
      await Navigator.of(context, rootNavigator: true).push<bool>(
        MaterialPageRoute(
          builder: (_) => DriverPlaceScreen(
            driverName: driverName,
            source: source,
            canSendRequest: canSendRequest,
          ),
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: Text(driverName)),
    body: AsyncView(
      value: _withoutOutdated(ref.watch(source)),
      onRetry: () => ref.invalidate(source),
      builder: (place) => Column(
        children: [
          Expanded(
            child: LiveCarMap(car: place.driver.location, pickup: place.pickup),
          ),
          _Legend(driver: place.driver, canSendRequest: canSendRequest),
        ],
      ),
    ),
  );

  /// Taklif yopilgach joylashuv berilmaydi, ekranda eski joy qolib ketmasin.
  static AsyncValue<DriverNearPickup> _withoutOutdated(
    AsyncValue<DriverNearPickup> place,
  ) => switch (place) {
    AsyncValue(:final error?, :final stackTrace?) => AsyncError(
      error,
      stackTrace,
    ),
    _ => place,
  };
}

class _Legend extends ConsumerWidget {
  const _Legend({required this.driver, required this.canSendRequest});

  final DriverPlace driver;
  final bool canSendRequest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(serverClockProvider).now();
    final colors = Theme.of(context).colorScheme;
    final updatedAt = driver.updatedAt;
    return ColoredBox(
      color: colors.card,
      child: SafeArea(
        minimum: const EdgeInsets.all(AppSpacing.medium),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.cardGap,
          children: [
            if (!driver.onTheWay)
              PlaceName(
                driver.location,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            IconLine(
              icon: Icons.directions_car_outlined,
              text: switch (updatedAt) {
                null => l10n.driverStartsHere(formatTime(driver.departAt)),
                final time when isCarSignalLost(time, now) =>
                  l10n.driverSignalLost(formatTime(time)),
                final time => l10n.driverIsHere(formatTime(time)),
              },
            ),
            IconLine(icon: Icons.place, text: l10n.yourPickup),
            if (canSendRequest)
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l10n.sendRequest),
              ),
          ],
        ),
      ),
    );
  }
}
