import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api_trip_repository.dart';
import '../domain/passenger_match.dart';
import '../domain/radius_limits.dart';
import '../domain/saved_route.dart';
import '../domain/trip.dart';

class TripsViewModel extends AsyncNotifier<List<Trip>> {
  @override
  Future<List<Trip>> build() => ref.watch(tripRepositoryProvider).loadTrips();

  Future<void> publish(NewTrip trip) async {
    await ref.read(tripRepositoryProvider).publish(trip);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> start(String tripId) async {
    await ref.read(tripRepositoryProvider).start(tripId);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> complete(String tripId) async {
    await ref.read(tripRepositoryProvider).complete(tripId);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> cancel(String tripId) async {
    await ref.read(tripRepositoryProvider).cancel(tripId);
    if (ref.mounted) ref.invalidateSelf();
  }
}

final tripsProvider =
    AsyncNotifierProvider.autoDispose<TripsViewModel, List<Trip>>(
      TripsViewModel.new,
    );

final radiusLimitsProvider = FutureProvider.autoDispose<RadiusLimits>(
  (ref) => ref.watch(tripRepositoryProvider).loadRadiusLimits(),
);

final passengersProvider = FutureProvider.autoDispose
    .family<List<PassengerMatch>, String>(
      (ref, tripId) => ref.watch(tripRepositoryProvider).loadPassengers(tripId),
    );

class SavedRoutesViewModel extends AsyncNotifier<List<SavedRoute>> {
  @override
  Future<List<SavedRoute>> build() =>
      ref.watch(tripRepositoryProvider).loadSavedRoutes();

  Future<void> save(NewSavedRoute route) async {
    await ref.read(tripRepositoryProvider).saveRoute(route);
    if (ref.mounted) ref.invalidateSelf();
  }

  Future<void> delete(String routeId) async {
    await ref.read(tripRepositoryProvider).deleteSavedRoute(routeId);
    if (ref.mounted) ref.invalidateSelf();
  }
}

final savedRoutesProvider =
    AsyncNotifierProvider.autoDispose<SavedRoutesViewModel, List<SavedRoute>>(
      SavedRoutesViewModel.new,
    );
