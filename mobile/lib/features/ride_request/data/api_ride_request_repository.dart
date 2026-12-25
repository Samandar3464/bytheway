import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/map/geo_point.dart';
import '../../../core/network/api_client.dart';
import '../../trip/domain/driver_place.dart';
import '../domain/ride_request.dart';
import '../domain/ride_request_repository.dart';
import '../domain/saved_request.dart';
import '../domain/trip_match.dart';

class ApiRideRequestRepository implements RideRequestRepository {
  const ApiRideRequestRepository(this._api);

  static const _path = '/api/v1/ride-requests';
  static const _savedRequests = '/api/v1/saved-requests';

  final ApiClient _api;

  @override
  Future<List<RideRequest>> loadRequests() =>
      _api.getPage(_path, RideRequest.fromJson);

  @override
  Future<RideRequest> open(NewRideRequest request) async =>
      RideRequest.fromJson(
        await _api.post(_path, {
          'pickup': request.pickup.toJson(),
          'dropoff': request.dropoff.toJson(),
          'departAt': request.departAt.toUtc().toIso8601String(),
          'partySize': request.partySize,
          'pricePerPerson': request.pricePerPerson,
        }),
      );

  @override
  Future<void> move(
    String requestId, {
    required GeoPoint pickup,
    required GeoPoint dropoff,
  }) => _api.put('$_path/$requestId/route', {
    'pickup': pickup.toJson(),
    'dropoff': dropoff.toJson(),
  });

  @override
  Future<void> extend(String requestId, Duration extra) =>
      _api.post('$_path/$requestId/extend', {'minutes': extra.inMinutes});

  @override
  Future<void> cancel(String requestId) =>
      _api.post('$_path/$requestId/cancel');

  @override
  Future<List<TripMatch>> loadMatches(String requestId) =>
      _api.getPage('$_path/$requestId/matches', TripMatch.fromJson);

  @override
  Future<DriverNearPickup> loadDriverPlace(
    String requestId,
    String tripId,
  ) async => DriverNearPickup.fromJson(
    await _api.get('$_path/$requestId/matches/$tripId/driver-place'),
  );

  @override
  Future<List<SavedRequest>> loadSavedRequests() =>
      _api.getPage(_savedRequests, SavedRequest.fromJson);

  @override
  Future<void> saveRequest(NewSavedRequest request) =>
      _api.post(_savedRequests, {
        'name': request.name,
        'pickup': request.pickup.toJson(),
        'dropoff': request.dropoff.toJson(),
        'partySize': request.partySize,
        'pricePerPerson': request.pricePerPerson,
      });

  @override
  Future<void> deleteSavedRequest(String requestId) =>
      _api.delete('$_savedRequests/$requestId');
}

final rideRequestRepositoryProvider = Provider<RideRequestRepository>(
  (ref) => ApiRideRequestRepository(ref.watch(apiClientProvider)),
);
