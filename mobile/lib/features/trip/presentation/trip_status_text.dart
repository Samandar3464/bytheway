import '../../../l10n/app_localizations.dart';
import '../domain/trip.dart';

String tripStatusText(AppLocalizations l10n, TripStatus status) =>
    switch (status) {
      TripStatus.planned => l10n.tripPlanned,
      TripStatus.active => l10n.tripActive,
      TripStatus.completed => l10n.tripCompleted,
      TripStatus.cancelled => l10n.cancelled,
    };
