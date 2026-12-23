import '../../l10n/app_localizations.dart';
import '../network/api_exception.dart';

String errorText(AppLocalizations l10n, Object error) {
  final code = error is ApiException ? error.code : ApiException.unknown;
  return switch (code) {
    ApiException.network => l10n.errorNetwork,
    'PHONE_REQUIRED' => l10n.errorPhoneRequired,
    'USER_BLOCKED' => l10n.errorBlocked,
    'TELEGRAM_FAILED' ||
    'TELEGRAM_TOKEN_INVALID' ||
    'TELEGRAM_TOKEN_USED' => l10n.errorTelegram,
    'DOCUMENT_FORMAT_UNSUPPORTED' => l10n.errorDocumentFormat,
    'VERIFICATION_ALREADY_SUBMITTED' => l10n.errorAlreadySubmitted,
    'DEPARTURE_IN_PAST' => l10n.errorDepartureInPast,
    'ROUTE_NOT_FOUND' => l10n.errorRouteNotFound,
    'ROUTING_UNAVAILABLE' => l10n.errorRoutingUnavailable,
    'SAME_POINTS' => l10n.errorSamePoints,
    'DRIVER_NOT_APPROVED' => l10n.driverApprovalNeeded,
    'TRIP_CLOSED' || 'RIDE_REQUEST_CLOSED' => l10n.errorListingClosed,
    'OFFER_EXPIRED' => l10n.errorOfferExpired,
    'OFFER_CLOSED' => l10n.errorOfferClosed,
    'OFFER_ALREADY_PENDING' => l10n.errorOfferAlreadyPending,
    'ROUTE_MISMATCH' => l10n.errorRouteMismatch,
    'NO_FREE_SEATS' => l10n.errorNoFreeSeats,
    'BOOKING_CLOSED' => l10n.errorBookingClosed,
    'TRIP_NOT_STARTED' => l10n.errorTripNotStarted,
    'TRIP_ALREADY_STARTED' ||
    'BOOKING_STATUS_CHANGED' => l10n.errorStatusChanged,
    'ANOTHER_TRIP_ACTIVE' => l10n.errorAnotherTripActive,
    'PASSENGERS_LEFT' => l10n.errorPassengersLeft,
    'PASSENGER_ON_BOARD' => l10n.errorPassengerOnBoard,
    'NO_SHOW_TOO_EARLY' => l10n.errorNoShowTooEarly,
    'ALREADY_COMPLAINED' => l10n.errorAlreadyComplained,
    'ALREADY_RATED' => l10n.errorAlreadyRated,
    _ => l10n.errorUnknown,
  };
}
