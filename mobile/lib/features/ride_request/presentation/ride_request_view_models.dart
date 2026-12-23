import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api_ride_request_repository.dart';
import '../domain/ride_request.dart';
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
