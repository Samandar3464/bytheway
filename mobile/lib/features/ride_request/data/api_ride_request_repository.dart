import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/ride_request.dart';
import '../domain/ride_request_repository.dart';
import '../domain/trip_match.dart';

class ApiRideRequestRepository implements RideRequestRepository {
  const ApiRideRequestRepository(this._api);

  static const _path = '/api/v1/ride-requests';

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
  Future<void> cancel(String requestId) =>
      _api.post('$_path/$requestId/cancel');

  @override
  Future<List<TripMatch>> loadMatches(String requestId) =>
      _api.getPage('$_path/$requestId/matches', TripMatch.fromJson);
}

final rideRequestRepositoryProvider = Provider<RideRequestRepository>(
  (ref) => ApiRideRequestRepository(ref.watch(apiClientProvider)),
);
