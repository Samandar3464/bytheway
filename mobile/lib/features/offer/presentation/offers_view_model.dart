import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/map/live_car.dart';
import '../../../core/network/server_clock.dart';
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
      _untilExpiry(ref, ref.watch(offerRepositoryProvider).loadOffers());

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
      return _untilExpiry(
        ref,
        ref.watch(offerRepositoryProvider).loadOffersOf(rideRequestId),
      );
    });

final tripOffersProvider = FutureProvider.autoDispose
    .family<List<Offer>, String>((ref, tripId) {
      _keepAnswering(ref);
      return _untilExpiry(
        ref,
        ref.watch(offerRepositoryProvider).loadTripOffers(tripId),
      );
    });

final offerDriverPlaceProvider = FutureProvider.autoDispose
    .family<DriverNearPickup, Offer>((ref, offer) async {
      final driver = await followCar(
        ref,
        ref.watch(offerRepositoryProvider).loadDriverPlace(offer.id),
      );
      return DriverNearPickup(driver: driver, pickup: offer.pickup);
    });

/// Server taklifni bir oz kech yopsa ham so'rov ketma-ket ketavermasin.
const _shortestWait = Duration(seconds: 5);

/// Ochiq turgan sahifada muddati o'tgan taklifning tugmalari qolib ketmasin:
/// eng yaqin muddat tugaganda ro'yxat qayta olinadi.
Future<List<Offer>> _untilExpiry(Ref ref, Future<List<Offer>> request) async {
  final offers = await request;
  if (!ref.mounted) return offers;
  final now = ref.read(serverClockProvider).now();
  final waits = offers
      .where((offer) => offer.status == OfferStatus.pending)
      .map((offer) => offer.expiresAt.difference(now));
  if (waits.isEmpty) return offers;
  final nearest = waits.reduce((a, b) => a < b ? a : b);
  final timer = Timer(
    nearest < _shortestWait ? _shortestWait : nearest,
    ref.invalidateSelf,
  );
  ref.onDispose(timer.cancel);
  return offers;
}

/// Taklifga javob beradigan view model so'rov tugaguncha yo'qolmasin.
void _keepAnswering(Ref ref) => ref.listen(offersProvider.notifier, (_, _) {});
