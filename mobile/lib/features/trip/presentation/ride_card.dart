import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../core/map/navigator_link.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/button_styles.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/one_line_text.dart';
import '../../../core/widgets/price_tag.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../../booking/domain/booking.dart';
import '../../booking/presentation/booking_status_badge.dart';
import '../../booking/presentation/bookings_view_model.dart';
import '../../feedback/presentation/rate_button.dart';

/// Safardagi bitta yo'lovchi va unga qo'yiladigan belgilar.
class RideCard extends ConsumerStatefulWidget {
  const RideCard({
    required this.booking,
    required this.onTheWay,
    this.isNext = false,
    super.key,
  });

  final Booking booking;
  final bool onTheWay;

  /// Yo'ldagi haydovchi navbatdagi olib ketadigan odam.
  final bool isNext;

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
    return AppCard(
      highlighted: widget.isNext,
      children: [
        CardHeader(
          title: booking.counterpartName,
          badge: widget.isNext
              ? StatusBadge(l10n.nextPassenger, tone: StatusTone.waiting)
              : bookingStatusBadge(l10n, booking.status),
          price: PriceTag(booking.pricePerPerson, active: target != null),
          details: [
            Text(
              '${l10n.peopleCount(booking.partySize)} · '
              '${formatTime(booking.pickupAt)}',
            ),
          ],
        ),
        if (booking.status == BookingStatus.completed)
          RateButton(bookingId: booking.id),
        if (target != null)
          _ButtonRow(
            children: [
              FilledButton.icon(
                style: ButtonStyles.tonal(context).merge(_narrowPadding),
                icon: const Icon(Icons.near_me_outlined),
                label: Text(l10n.openRoute),
                onPressed: () => openNavigator(target),
              ),
              if (phone != null)
                OutlinedButton.icon(
                  style: _largeButton,
                  icon: const Icon(Icons.phone_outlined),
                  label: OneLineText(l10n.call),
                  onPressed: () => launchUrl(Uri(scheme: 'tel', path: phone)),
                ),
            ],
          ),
        if (target != null && widget.onTheWay)
          _ButtonRow(children: _marks(l10n, booking.status)),
      ],
    );
  }

  /// Haydovchi rulda bosadi, shuning uchun tugmalar katta.
  static final _largeButton = OutlinedButton.styleFrom(
    minimumSize: const Size(0, 52),
    padding: _buttonPadding,
  );
  static final _narrowPadding = FilledButton.styleFrom(padding: _buttonPadding);

  /// Ruscha yozuv ham yonma-yon ikki tugmaga sig'sin.
  static const _buttonPadding = EdgeInsets.symmetric(
    horizontal: AppSpacing.small,
  );

  List<Widget> _marks(AppLocalizations l10n, BookingStatus status) =>
      status == BookingStatus.accepted
      ? [
          OutlinedButton(
            style: ButtonStyles.danger(context).merge(_largeButton),
            onPressed: _onMark(RideMark.noShow),
            child: Text(l10n.markNoShow),
          ),
          FilledButton(
            onPressed: _onMark(RideMark.pickedUp),
            child: Text(l10n.markPickedUp),
          ),
        ]
      : [
          FilledButton(
            onPressed: _onMark(RideMark.droppedOff),
            child: Text(l10n.markDroppedOff),
          ),
        ];

  VoidCallback? _onMark(RideMark mark) => _busy ? null : () => _mark(mark);
}

class _ButtonRow extends StatelessWidget {
  const _ButtonRow({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.small,
    children: [for (final child in children) Expanded(child: child)],
  );
}
