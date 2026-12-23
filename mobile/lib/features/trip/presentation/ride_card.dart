import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/map/navigator_link.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import '../../booking/domain/booking.dart';
import '../../booking/presentation/booking_list.dart';
import '../../booking/presentation/bookings_view_model.dart';
import '../../feedback/presentation/rate_button.dart';

/// Safardagi bitta yo'lovchi va unga qo'yiladigan belgilar.
class RideCard extends ConsumerStatefulWidget {
  const RideCard({required this.booking, required this.onTheWay, super.key});

  final Booking booking;
  final bool onTheWay;

  @override
  ConsumerState<RideCard> createState() => _RideCardState();
}

class _RideCardState extends ConsumerState<RideCard> {
  bool _busy = false;

  Future<void> _mark(RideMark mark) async {
    setState(() => _busy = true);
    try {
      await ref.read(bookingsProvider.notifier).mark(widget.booking.id, mark);
    } on Exception catch (error) {
      if (mounted) showError(context, error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final booking = widget.booking;
    final phone = booking.counterpartPhone;
    final target = switch (booking.status) {
      BookingStatus.accepted => booking.pickup,
      BookingStatus.pickedUp => booking.dropoff,
      _ => null,
    };
    return Card(
      child: Column(
        children: [
          ListTile(
            title: Text(
              '${booking.counterpartName} · '
              '${formatPrice(l10n, booking.pricePerPerson)}',
            ),
            subtitle: Text(
              '${bookingStatusText(l10n, booking.status)} · '
              '${l10n.peopleCount(booking.partySize)} · '
              '${formatTime(booking.pickupAt)}',
            ),
            trailing: phone == null
                ? null
                : IconButton(
                    tooltip: phone,
                    icon: const Icon(Icons.phone),
                    onPressed: () => launchUrl(Uri(scheme: 'tel', path: phone)),
                  ),
          ),
          if (booking.status == BookingStatus.completed)
            RateButton(bookingId: booking.id),
          if (target != null)
            OverflowBar(
              alignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  icon: const Icon(Icons.navigation),
                  label: Text(l10n.openRoute),
                  onPressed: () => openNavigator(target),
                ),
                if (widget.onTheWay) ..._marks(l10n, booking.status),
              ],
            ),
        ],
      ),
    );
  }

  List<Widget> _marks(AppLocalizations l10n, BookingStatus status) => [
    for (final (mark, label)
        in status == BookingStatus.accepted
            ? [
                (RideMark.noShow, l10n.markNoShow),
                (RideMark.pickedUp, l10n.markPickedUp),
              ]
            : [(RideMark.droppedOff, l10n.markDroppedOff)])
      TextButton(
        onPressed: _busy ? null : () => _mark(mark),
        child: Text(label),
      ),
  ];
}
