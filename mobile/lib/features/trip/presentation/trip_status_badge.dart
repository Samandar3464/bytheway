import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/trip.dart';

StatusBadge tripStatusBadge(AppLocalizations l10n, TripStatus status) {
  final (text, tone) = switch (status) {
    TripStatus.planned => (l10n.tripPlanned, StatusTone.waiting),
    TripStatus.active => (l10n.tripActive, StatusTone.success),
    TripStatus.completed => (l10n.tripCompleted, StatusTone.neutral),
    TripStatus.cancelled => (l10n.cancelled, StatusTone.error),
  };
  return StatusBadge(text, tone: tone);
}
