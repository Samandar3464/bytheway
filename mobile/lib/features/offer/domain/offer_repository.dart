import 'offer.dart';

abstract interface class OfferRepository {
  Future<List<Offer>> loadOffers();

  /// Yo'lovchining bitta e'loni bo'yicha takliflar.
  Future<List<Offer>> loadOffersOf(String rideRequestId);
  Future<void> propose({
    required String tripId,
    required String rideRequestId,
    required int pricePerPerson,
  });
  Future<void> counter(String offerId, int pricePerPerson);
  Future<void> accept(String offerId);
  Future<void> reject(String offerId);
  Future<void> withdraw(String offerId);
}
