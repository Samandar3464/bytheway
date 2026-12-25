import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/map/geo_point.dart';
import '../../../core/map/live_car.dart';
import '../../trip/domain/driver_place.dart';
import '../data/api_ride_request_repository.dart';
import '../domain/ride_request.dart';
import '../domain/saved_request.dart';
import '../domain/trip_match.dart';

class RideRequestsViewModel extends AsyncNotifier<List<RideRequest>> {
  @override
  Future<List<RideRequest>> build() =>
      ref.watch(rideRequestRepositoryProvider).loadRequests();

  Future<RideRequest> open(NewRideRequest request) async {
    final opened = await ref.read(rideRequestRepositoryProvider).open(request);
    if (ref.mounted) ref.invalidateSelf();
    return opened;
  }

  Future<void> move(
    String requestId, {
    required GeoPoint pickup,
    required GeoPoint dropoff,
  }) async {
    await ref
        .read(rideRequestRepositoryProvider)
        .move(requestId, pickup: pickup, dropoff: dropoff);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> extend(String requestId, Duration extra) async {
    await ref.read(rideRequestRepositoryProvider).extend(requestId, extra);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> cancel(String requestId) async {
    await ref.read(rideRequestRepositoryProvider).cancel(requestId);
    if (ref.mounted) ref.invalidateSelf();
  }
}

final rideRequestsProvider =
    AsyncNotifierProvider.autoDispose<RideRequestsViewModel, List<RideRequest>>(
      RideRequestsViewModel.new,
    );

final matchesProvider = FutureProvider.autoDispose
    .family<List<TripMatch>, String>(
      (ref, requestId) =>
          ref.watch(rideRequestRepositoryProvider).loadMatches(requestId),
    );

final matchedDriverPlaceProvider = FutureProvider.autoDispose
    .family<DriverNearPickup, ({String requestId, String tripId})>((
      ref,
      match,
    ) {
      return followCar(
        ref,
        ref
            .watch(rideRequestRepositoryProvider)
            .loadDriverPlace(match.requestId, match.tripId),
      );
    });

class SavedRequestsViewModel extends AsyncNotifier<List<SavedRequest>> {
  @override
  Future<List<SavedRequest>> build() =>
      ref.watch(rideRequestRepositoryProvider).loadSavedRequests();

  Future<void> save(NewSavedRequest request) async {
    await ref.read(rideRequestRepositoryProvider).saveRequest(request);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> delete(String requestId) async {
    await ref.read(rideRequestRepositoryProvider).deleteSavedRequest(requestId);
    if (ref.mounted) ref.invalidateSelf();
  }
}

final savedRequestsProvider =
    AsyncNotifierProvider.autoDispose<
      SavedRequestsViewModel,
      List<SavedRequest>
    >(SavedRequestsViewModel.new);
