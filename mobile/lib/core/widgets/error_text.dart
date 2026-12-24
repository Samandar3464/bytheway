import '../../l10n/app_localizations.dart';
import '../network/api_exception.dart';

String errorText(AppLocalizations l10n, Object error) {
  final code = error is ApiException ? error.code : ApiException.unknown;
  return switch (code) {
    ApiException.network => l10n.errorNetwork,
    'USER_BLOCKED' => l10n.errorBlocked,
    'LOGIN_CODE_INVALID' => l10n.errorLoginCode,
    'LOGIN_REQUEST_EXPIRED' => l10n.errorLoginExpired,
    'TELEGRAM_BOT_UNAVAILABLE' => l10n.errorBotUnavailable,
    'TELEGRAM_NOT_OPENED' => l10n.errorTelegramNotOpened,
    'DOCUMENT_FORMAT_UNSUPPORTED' ||
    'PHOTO_FORMAT_UNSUPPORTED' => l10n.errorDocumentFormat,
    'PHOTO_TOO_LARGE' => l10n.errorPhotoTooLarge,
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
    'TRIP_NOT_MATCHING' => l10n.errorTripNotMatching,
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
    'TOO_MANY_REQUESTS' => l10n.errorTooManyRequests,
    _ => l10n.errorUnknown,
  };
}
