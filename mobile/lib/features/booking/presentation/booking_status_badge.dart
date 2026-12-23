import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/booking.dart';

StatusBadge bookingStatusBadge(AppLocalizations l10n, BookingStatus status) {
  final (text, tone) = switch (status) {
    BookingStatus.accepted => (l10n.requestMatched, StatusTone.success),
    BookingStatus.pickedUp => (l10n.tripActive, StatusTone.success),
    BookingStatus.completed => (l10n.tripCompleted, StatusTone.neutral),
    BookingStatus.cancelled => (l10n.cancelled, StatusTone.error),
    BookingStatus.noShow => (l10n.bookingNoShow, StatusTone.error),
  };
  return StatusBadge(text, tone: tone);
}
