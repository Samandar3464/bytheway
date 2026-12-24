import '../../trip/domain/driver_place.dart';
import 'offer.dart';

abstract interface class OfferRepository {
  Future<List<Offer>> loadOffers();

  /// Yo'lovchining bitta e'loni bo'yicha takliflar.
  Future<List<Offer>> loadOffersOf(String rideRequestId);

  /// Haydovchining bitta safari bo'yicha takliflar.
  Future<List<Offer>> loadTripOffers(String tripId);
  Future<DriverPlace> loadDriverPlace(String offerId);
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
