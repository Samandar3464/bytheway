import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/map/geo_point.dart';
import '../../../core/network/api_client.dart';
import '../domain/passenger_match.dart';
import '../domain/radius_limits.dart';
import '../domain/saved_route.dart';
import '../domain/trip.dart';
import '../domain/trip_repository.dart';

class ApiTripRepository implements TripRepository {
  const ApiTripRepository(this._api);

  static const _trips = '/api/v1/trips';
  static const _savedRoutes = '/api/v1/saved-routes';

  /// Har yo'lovchi uchun qo'shimcha yo'l hisoblanadi, shuning uchun sahifa kichik.
  static const _passengerPageSize = 20;

  final ApiClient _api;

  @override
  Future<List<Trip>> loadTrips() => _api.getPage(_trips, Trip.fromJson);

  @override
  Future<RadiusLimits> loadRadiusLimits() async =>
      RadiusLimits.fromJson(await _api.get('/api/v1/driver-radius'));

  @override
  Future<void> publish(NewTrip trip) => _api.post(_trips, {
    'start': trip.start.toJson(),
    'end': trip.end.toJson(),
    'departAt': trip.departAt.toUtc().toIso8601String(),
    'seats': trip.seats,
    'radiusKm': trip.radiusKm,
    'pricePerPerson': trip.pricePerPerson,
  });

  @override
  Future<void> cancel(String tripId) => _api.post('$_trips/$tripId/cancel');

  @override
  Future<void> start(String tripId) => _api.post('$_trips/$tripId/start');

  @override
  Future<void> complete(String tripId) => _api.post('$_trips/$tripId/complete');

  @override
  Future<void> reportLocation(String tripId, GeoPoint point) =>
      _api.post('$_trips/$tripId/location', point.toJson());

  @override
  Future<List<PassengerMatch>> loadPassengers(String tripId) => _api.getPage(
    '$_trips/$tripId/matches',
    PassengerMatch.fromJson,
    size: _passengerPageSize,
  );

  @override
  Future<List<SavedRoute>> loadSavedRoutes() =>
      _api.getPage(_savedRoutes, SavedRoute.fromJson);

  @override
  Future<void> saveRoute(NewSavedRoute route) => _api.post(_savedRoutes, {
    'name': route.name,
    'start': route.start.toJson(),
    'end': route.end.toJson(),
    'radiusKm': route.radiusKm,
    'seats': route.seats,
    'pricePerPerson': route.pricePerPerson,
  });

  @override
  Future<void> deleteSavedRoute(String routeId) =>
      _api.delete('$_savedRoutes/$routeId');
}

final tripRepositoryProvider = Provider<TripRepository>(
  (ref) => ApiTripRepository(ref.watch(apiClientProvider)),
);
