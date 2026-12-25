import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/live/live_signal.dart';
import '../core/role/role_controller.dart';
import '../features/offer/presentation/negotiations_tab.dart';
import 'router.dart';

/// Xabar bosilganda ochiladigan bo'lim. `null` bo'lsa, xabar ko'rsatilmaydi.
String? routeOf(LiveSignal signal) => switch (signal) {
  LiveSignal.offerReceived ||
  LiveSignal.offerAccepted ||
  LiveSignal.bookingCancelled ||
  LiveSignal.driverDeparted => Routes.negotiations,
  LiveSignal.matchFound ||
  LiveSignal.rideRequestCancelled ||
  LiveSignal.rideRequestExpiring => Routes.rideRequests,
  LiveSignal.passengerFound || LiveSignal.tripCancelled => Routes.trips,
  LiveSignal.driverRevoked => Routes.driver,
  LiveSignal.offerClosed ||
  LiveSignal.bookingUpdated ||
  LiveSignal.driverReviewed => null,
};

/// Xabar haqidagi bo'limni ochadi, Kelishuv ekranida kerakli varaqni ham.
void openSignal(WidgetRef ref, LiveSignal signal) {
  final route = routeOf(signal);
  if (route == null) return;
  final role = switch (route) {
    Routes.rideRequests => Role.passenger,
    Routes.trips => Role.driver,
    _ => null,
  };
  if (role != null) unawaited(ref.read(roleProvider.notifier).choose(role));
  if (route == Routes.negotiations) {
    ref
        .read(negotiationsTabProvider.notifier)
        .show(
          signal == LiveSignal.offerReceived
              ? NegotiationsTab.offers
              : NegotiationsTab.bookings,
        );
  }
  ref.read(routerProvider).go(route);
}
