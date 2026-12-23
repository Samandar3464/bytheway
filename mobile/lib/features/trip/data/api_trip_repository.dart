import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/saved_route.dart';
import '../domain/trip.dart';
import '../domain/trip_repository.dart';

class ApiTripRepository implements TripRepository {
  const ApiTripRepository(this._api);

  static const _trips = '/api/v1/trips';
  static const _savedRoutes = '/api/v1/saved-routes';

  final ApiClient _api;

  @override
  Future<List<Trip>> loadTrips() => _api.getPage(_trips, Trip.fromJson);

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
  Future<List<SavedRoute>> loadSavedRoutes() =>
      _api.getPage(_savedRoutes, SavedRoute.fromJson);

  @override
  Future<void> saveRoute(SavedRoute route) => _api.post(_savedRoutes, {
    'name': route.name,
    'start': route.start.toJson(),
    'end': route.end.toJson(),
    'radiusKm': route.radiusKm,
    'pricePerPerson': route.pricePerPerson,
  });
}

final tripRepositoryProvider = Provider<TripRepository>(
  (ref) => ApiTripRepository(ref.watch(apiClientProvider)),
);
