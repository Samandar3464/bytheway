import '../../../core/map/geo_point.dart';
import '../../trip/domain/driver_place.dart';
import 'ride_request.dart';
import 'saved_request.dart';
import 'trip_match.dart';

abstract interface class RideRequestRepository {
  Future<List<RideRequest>> loadRequests();
  Future<RideRequest> open(NewRideRequest request);
  Future<void> move(
    String requestId, {
    required GeoPoint pickup,
    required GeoPoint dropoff,
  });
  Future<void> extend(String requestId, Duration extra);
  Future<void> cancel(String requestId);
  Future<List<TripMatch>> loadMatches(String requestId);
  Future<DriverNearPickup> loadDriverPlace(String requestId, String tripId);
  Future<List<SavedRequest>> loadSavedRequests();
  Future<void> saveRequest(NewSavedRequest request);
  Future<void> deleteSavedRequest(String requestId);
}
