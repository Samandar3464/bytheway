import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/map/live_car_map.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/icon_line.dart';
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/booking.dart';
import 'approach_line.dart';
import 'bookings_view_model.dart';

/// Yo'lga chiqqan haydovchi kutayotgan yo'lovchining xaritasida.
class DriverMapScreen extends ConsumerWidget {
  const DriverMapScreen({required this.booking, super.key});

  final Booking booking;

  static Future<void> open(BuildContext context, Booking booking) =>
      Navigator.of(context, rootNavigator: true).push<void>(
        MaterialPageRoute(builder: (_) => DriverMapScreen(booking: booking)),
      );

  /// Yo'lovchi mashinaga chiqsa yoki safar bekor bo'lsa, kuzatish tugaydi.
  void _closeWhenOver(BuildContext context, List<Booking>? bookings) {
    if (bookings == null) return;
    final stillWaiting = bookings.any(
      (current) =>
          current.id == booking.id && current.status == BookingStatus.accepted,
    );
    if (!stillWaiting) Navigator.removeRoute(context, ModalRoute.of(context)!);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final approach = approachProvider(booking.id);
    ref.listen(
      bookingsProvider,
      (_, bookings) => _closeWhenOver(context, bookings.value),
    );
    return Scaffold(
      appBar: AppBar(title: Text(booking.counterpartName)),
      body: Column(
        children: [
          Expanded(
            child: AsyncView(
              value: ref.watch(approach),
              onRetry: () => ref.invalidate(approach),
              builder: (approach) => switch (approach.location) {
                final car? => LiveCarMap(car: car, pickup: booking.pickup),
                null => StateMessage(
                  icon: Icons.directions_car_outlined,
                  title: l10n.driverNotStarted,
                ),
              },
            ),
          ),
          ColoredBox(
            color: colors.card,
            child: SafeArea(
              minimum: const EdgeInsets.all(AppSpacing.medium),
              child: Column(
                spacing: AppSpacing.cardGap,
                children: [
                  ApproachLine(bookingId: booking.id),
                  IconLine(
                    icon: Icons.place,
                    iconColor: colors.primary,
                    text: l10n.yourPickup,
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

/// Haydovchi yo'lga chiqmaguncha ko'rsatadigan joy yo'q, tugma ham chiqmaydi.
class DriverMapButton extends ConsumerWidget {
  const DriverMapButton({required this.booking, super.key});

  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final approach = ref.watch(approachProvider(booking.id)).value;
    if (approach?.location == null) return const SizedBox.shrink();
    return OutlinedButton.icon(
      icon: const Icon(Icons.map_outlined),
      label: Text(AppLocalizations.of(context).showDriverOnMap),
      onPressed: () => DriverMapScreen.open(context, booking),
    );
  }
}
