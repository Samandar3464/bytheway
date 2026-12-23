import '../core/live/live_signal.dart';
import 'router.dart';

/// Xabar bosilganda ochiladigan bo'lim. `null` bo'lsa, xabar ko'rsatilmaydi.
String? routeOf(LiveSignal signal) => switch (signal) {
  LiveSignal.offerReceived ||
  LiveSignal.offerAccepted ||
  LiveSignal.bookingCancelled ||
  LiveSignal.driverDeparted => Routes.negotiations,
  LiveSignal.matchFound => Routes.rideRequests,
  LiveSignal.passengerFound => Routes.trips,
  LiveSignal.offerClosed || LiveSignal.bookingUpdated => null,
};
