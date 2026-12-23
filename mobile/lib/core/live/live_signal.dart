/// Serverdagi o'zgarish turi. Ma'lumotning o'zi odatdagi API'dan olinadi.
enum LiveSignal {
  offerReceived('OFFER_RECEIVED'),
  offerAccepted('OFFER_ACCEPTED'),
  offerClosed('OFFER_CLOSED'),
  bookingCancelled('BOOKING_CANCELLED'),
  bookingUpdated('BOOKING_UPDATED'),
  driverDeparted('DRIVER_DEPARTED'),
  passengerFound('PASSENGER_FOUND'),
  matchFound('MATCH_FOUND'),
  driverReviewed('DRIVER_REVIEWED');

  const LiveSignal(this.code);

  final String code;

  /// Eski ilova yangi serverning notanish signalini o'tkazib yuboradi.
  static LiveSignal? of(Object? code) =>
      values.where((signal) => signal.code == code).firstOrNull;
}
