import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../booking/presentation/bookings_view_model.dart';
import '../../ride_request/presentation/ride_request_view_models.dart';
import '../../trip/domain/driver_place.dart';
import '../data/api_offer_repository.dart';
import '../domain/offer.dart';
import '../domain/offer_repository.dart';

class OffersViewModel extends AsyncNotifier<List<Offer>> {
  OfferRepository get _offers => ref.read(offerRepositoryProvider);

  @override
  Future<List<Offer>> build() =>
      ref.watch(offerRepositoryProvider).loadOffers();

  Future<void> propose({
    required String tripId,
    required String rideRequestId,
    required int pricePerPerson,
  }) => _change(
    _offers.propose(
      tripId: tripId,
      rideRequestId: rideRequestId,
      pricePerPerson: pricePerPerson,
    ),
  );

  Future<void> counter(String offerId, int pricePerPerson) =>
      _change(_offers.counter(offerId, pricePerPerson));

  Future<void> accept(String offerId) async {
    await _change(_offers.accept(offerId));
    if (!ref.mounted) return;
    ref
      ..invalidate(bookingsProvider)
      ..invalidate(rideRequestsProvider);
  }

  Future<void> reject(String offerId) => _change(_offers.reject(offerId));

  Future<void> withdraw(String offerId) => _change(_offers.withdraw(offerId));

  /// Rad etilgan amaldan keyin ham yangilanadi: demak, taklif holati eskirgan.
  Future<void> _change(Future<void> request) async {
    try {
      await request;
    } finally {
      if (ref.mounted) {
        ref
          ..invalidateSelf()
          ..invalidate(requestOffersProvider)
          ..invalidate(tripOffersProvider);
      }
    }
  }
}

final offersProvider =
    AsyncNotifierProvider.autoDispose<OffersViewModel, List<Offer>>(
      OffersViewModel.new,
    );

final requestOffersProvider = FutureProvider.autoDispose
    .family<List<Offer>, String>((ref, rideRequestId) {
      _keepAnswering(ref);
      return ref.watch(offerRepositoryProvider).loadOffersOf(rideRequestId);
    });

final tripOffersProvider = FutureProvider.autoDispose
    .family<List<Offer>, String>((ref, tripId) {
      _keepAnswering(ref);
      return ref.watch(offerRepositoryProvider).loadTripOffers(tripId);
    });

final offerDriverPlaceProvider = FutureProvider.autoDispose
    .family<DriverNearPickup, Offer>((ref, offer) async {
      final timer = Timer(driverPlaceRefresh, ref.invalidateSelf);
      ref.onDispose(timer.cancel);
      final driver = await ref
          .watch(offerRepositoryProvider)
          .loadDriverPlace(offer.id);
      return DriverNearPickup(driver: driver, pickup: offer.pickup);
    });

/// Taklifga javob beradigan view model so'rov tugaguncha yo'qolmasin.
void _keepAnswering(Ref ref) => ref.listen(offersProvider.notifier, (_, _) {});
