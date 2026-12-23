import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../core/share/share_sheet.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../l10n/app_localizations.dart';
import '../../feedback/presentation/complain.dart';
import '../../feedback/presentation/rate_button.dart';
import '../domain/booking.dart';
import 'approach_line.dart';
import 'bookings_view_model.dart';
import 'ride_summary.dart';

class BookingList extends ConsumerWidget {
  const BookingList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    value: ref.watch(bookingsProvider),
    onRetry: () => ref.invalidate(bookingsProvider),
    builder: (bookings) => RefreshableList(
      emptyText: AppLocalizations.of(context).noBookings,
      onRefresh: () => ref.refresh(bookingsProvider.future),
      children: [
        for (final booking in bookings) _BookingCard(booking: booking),
      ],
    ),
  );
}

class _BookingCard extends ConsumerWidget {
  const _BookingCard({required this.booking});

  final Booking booking;

  bool get _isAhead =>
      booking.status == BookingStatus.accepted ||
      booking.status == BookingStatus.pickedUp;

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
    final phone = booking.counterpartPhone;
    final vehicle = booking.vehicle;
    return Card(
      child: Column(
        children: [
          ListTile(
            isThreeLine: true,
            title: Text(
              '${booking.counterpartName} · '
              '${formatPrice(l10n, booking.pricePerPerson)}',
            ),
            subtitle: Text(
              '${bookingStatusText(l10n, booking.status)} · ${l10n.peopleCount(booking.partySize)} · '
              '${formatTime(booking.pickupAt)}\n'
              '${booking.iAmDriver ? l10n.passenger : '${vehicle.model}, ${vehicle.color}, ${vehicle.plate}'}',
            ),
            trailing: booking.status == BookingStatus.accepted
                ? TextButton(
                    onPressed: () => _cancel(context, ref),
                    child: Text(l10n.cancel),
                  )
                : null,
          ),
          if (!booking.iAmDriver && booking.status == BookingStatus.accepted)
            ApproachLine(bookingId: booking.id),
          if (booking.status == BookingStatus.completed)
            RateButton(bookingId: booking.id),
          if (phone != null)
            ListTile(
              leading: const Icon(Icons.phone),
              title: Text(phone),
              onTap: () => launchUrl(Uri(scheme: 'tel', path: phone)),
            ),
          OverflowBar(
            alignment: MainAxisAlignment.end,
            children: [
              if (_isAhead)
                TextButton.icon(
                  icon: const Icon(Icons.share),
                  label: Text(l10n.shareRide),
                  onPressed: () => ref
                      .read(shareSheetProvider)
                      .shareText(rideSummary(l10n, booking)),
                ),
              TextButton(
                onPressed: () => complain(context, ref, bookingId: booking.id),
                child: Text(l10n.complain),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

String bookingStatusText(AppLocalizations l10n, BookingStatus status) =>
    switch (status) {
      BookingStatus.accepted => l10n.requestMatched,
      BookingStatus.pickedUp => l10n.tripActive,
      BookingStatus.completed => l10n.tripCompleted,
      BookingStatus.cancelled => l10n.cancelled,
      BookingStatus.noShow => l10n.bookingNoShow,
    };

class _CancelDialog extends StatelessWidget {
  const _CancelDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      content: Text(l10n.cancelBookingQuestion),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.back),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.confirmCancel),
        ),
      ],
    );
  }
}
