import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../core/share/share_sheet.dart';
import '../../../core/photo/user_avatar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/button_styles.dart';
import '../../../core/widgets/dialog_buttons.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/price_tag.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/state_message.dart';
import '../../../core/widgets/vehicle_text.dart';
import '../../../l10n/app_localizations.dart';
import '../../feedback/presentation/complain.dart';
import '../../feedback/presentation/rate_button.dart';
import '../domain/booking.dart';
import 'approach_line.dart';
import 'booking_status_badge.dart';
import 'bookings_view_model.dart';
import 'driver_map_screen.dart';
import 'ride_summary.dart';

class BookingList extends ConsumerWidget {
  const BookingList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    value: ref.watch(bookingsProvider),
    onRetry: () => ref.invalidate(bookingsProvider),
    builder: (bookings) => RefreshableList(
      empty: StateMessage(
        icon: Icons.event_available,
        title: AppLocalizations.of(context).noBookings,
      ),
      onRefresh: () => ref.refresh(bookingsProvider.future),
      children: [
        for (final booking in bookings)
          _BookingItem(key: ValueKey(booking.id), booking: booking),
      ],
    ),
  );
}

/// Tugagan safar qisqa turadi, bosilsa to'liq karta ochiladi.
class _BookingItem extends StatefulWidget {
  const _BookingItem({required this.booking, super.key});

  final Booking booking;

  @override
  State<_BookingItem> createState() => _BookingItemState();
}

class _BookingItemState extends State<_BookingItem> {
  bool _expanded = false;

  void _toggle() => setState(() => _expanded = !_expanded);

  @override
  Widget build(BuildContext context) {
    final booking = widget.booking;
    if (booking.isAhead) return _BookingCard(booking: booking);
    return _expanded
        ? _BookingCard(booking: booking, onTap: _toggle)
        : _FinishedRide(booking: booking, onTap: _toggle);
  }
}

class _FinishedRide extends StatelessWidget {
  const _FinishedRide({required this.booking, required this.onTap});

  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return AppCard(
      onTap: onTap,
      children: [
        Row(
          spacing: AppSpacing.small,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    booking.counterpartName,
                    style: theme.textTheme.titleMedium,
                  ),
                  Text(
                    formatTime(booking.pickupAt),
                    style: theme.textTheme.bodySmall!.copyWith(color: muted),
                  ),
                ],
              ),
            ),
            bookingStatusBadge(AppLocalizations.of(context), booking.status),
            Icon(Icons.expand_more, color: muted),
          ],
        ),
      ],
    );
  }
}

class _BookingCard extends ConsumerWidget {
  const _BookingCard({required this.booking, this.onTap});

  final Booking booking;
  final VoidCallback? onTap;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => const _CancelDialog(),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref.read(bookingsProvider.notifier).cancel(booking.id);
    } on Exception catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final phone = booking.counterpartPhone;
    final vehicle = booking.vehicle;
    return AppCard(
      onTap: onTap,
      faded: booking.status == BookingStatus.cancelled,
      children: [
        CardHeader(
          leading: UserAvatar(
            name: booking.counterpartName,
            photoId: booking.counterpartPhotoId,
          ),
          title: booking.counterpartName,
          badge: bookingStatusBadge(l10n, booking.status),
          price: PriceTag(booking.pricePerPerson, active: booking.isAhead),
          details: [
            Text(
              '${l10n.peopleCount(booking.partySize)} · '
              '${formatTime(booking.pickupAt)}',
            ),
            if (booking.iAmDriver)
              Text(l10n.passenger)
            else
              VehicleText(
                description: '${vehicle.model}, ${vehicle.color}',
                plate: vehicle.plate,
                style: TextStyle(color: colors.onSurface),
              ),
          ],
        ),
        if (!booking.iAmDriver && booking.status == BookingStatus.accepted) ...[
          ApproachLine(bookingId: booking.id),
          DriverMapButton(booking: booking),
        ],
        if (phone != null && booking.isAhead)
          FilledButton.icon(
            icon: const Icon(Icons.phone_outlined),
            label: Text(formatPhone(phone)),
            onPressed: () => _call(phone),
          ),
        if (booking.status == BookingStatus.completed)
          RateButton(bookingId: booking.id),
        CardFooter(
          alignment: WrapAlignment.spaceBetween,
          children: [
            if (booking.isAhead)
              TextButton.icon(
                style: _footerButton,
                icon: const Icon(Icons.share_outlined),
                label: Text(l10n.shareRide),
                onPressed: () => ref
                    .read(shareSheetProvider)
                    .shareText(rideSummary(l10n, booking)),
              )
            else if (phone != null)
              TextButton.icon(
                style: _footerButton.merge(_muted(colors)),
                icon: const Icon(Icons.phone_outlined),
                label: Text(formatPhone(phone)),
                onPressed: () => _call(phone),
              ),
            TextButton(
              style: _footerButton.merge(_muted(colors)),
              onPressed: () => complain(context, ref, bookingId: booking.id),
              child: Text(l10n.complain),
            ),
            if (booking.status == BookingStatus.accepted)
              TextButton(
                style: _footerButton.merge(ButtonStyles.danger(context)),
                onPressed: () => _cancel(context, ref),
                child: Text(l10n.cancel),
              ),
          ],
        ),
      ],
    );
  }

  static final _footerButton = TextButton.styleFrom(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
  );

  ButtonStyle _muted(ColorScheme colors) =>
      TextButton.styleFrom(foregroundColor: colors.onSurfaceVariant);

  Future<void> _call(String phone) =>
      launchUrl(Uri(scheme: 'tel', path: phone));
}

class _CancelDialog extends StatelessWidget {
  const _CancelDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      icon: Icon(
        Icons.warning_amber,
        color: Theme.of(context).colorScheme.error,
      ),
      title: Text(l10n.cancelBookingQuestion, textAlign: TextAlign.center),
      content: DialogContent(
        child: Text(l10n.cancelBookingHint, textAlign: TextAlign.center),
      ),
      actions: [
        DialogButtons(
          submitText: l10n.confirmCancel,
          isDestructive: true,
          onSubmit: () => Navigator.pop(context, true),
        ),
      ],
    );
  }
}
