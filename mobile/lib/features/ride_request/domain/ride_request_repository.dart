import 'ride_request.dart';
import 'saved_request.dart';
import 'trip_match.dart';

abstract interface class RideRequestRepository {
  Future<List<RideRequest>> loadRequests();
  Future<RideRequest> open(NewRideRequest request);
  Future<void> cancel(String requestId);
  Future<List<TripMatch>> loadMatches(String requestId);
  Future<List<SavedRequest>> loadSavedRequests();
  Future<void> saveRequest(NewSavedRequest request);
  Future<void> deleteSavedRequest(String requestId);
}
