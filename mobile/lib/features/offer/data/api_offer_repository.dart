import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../trip/domain/driver_place.dart';
import '../domain/offer.dart';
import '../domain/offer_repository.dart';

class ApiOfferRepository implements OfferRepository {
  const ApiOfferRepository(this._api);

  static const _path = '/api/v1/offers';

  final ApiClient _api;

  @override
  Future<List<Offer>> loadOffers() => _api.getPage(_path, Offer.fromJson);

  @override
  Future<List<Offer>> loadOffersOf(String rideRequestId) => _api.getPage(
    _path,
    Offer.fromJson,
    filter: {'rideRequestId': rideRequestId},
  );

  @override
  Future<List<Offer>> loadTripOffers(String tripId) =>
      _api.getPage(_path, Offer.fromJson, filter: {'tripId': tripId});

  @override
  Future<DriverPlace> loadDriverPlace(String offerId) async =>
      DriverPlace.fromJson(await _api.get('$_path/$offerId/driver-place'));

  @override
  Future<void> propose({
    required String tripId,
    required String rideRequestId,
    required int pricePerPerson,
  }) => _api.post(_path, {
    'tripId': tripId,
    'rideRequestId': rideRequestId,
    'pricePerPerson': pricePerPerson,
  });

  @override
  Future<void> counter(String offerId, int pricePerPerson) =>
      _api.post('$_path/$offerId/counter', {'pricePerPerson': pricePerPerson});

  @override
  Future<void> accept(String offerId) => _api.post('$_path/$offerId/accept');

  @override
  Future<void> reject(String offerId) => _api.post('$_path/$offerId/reject');

  @override
  Future<void> withdraw(String offerId) => _api.post('$_path/$offerId/cancel');
}

final offerRepositoryProvider = Provider<OfferRepository>(
  (ref) => ApiOfferRepository(ref.watch(apiClientProvider)),
);
