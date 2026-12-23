import 'passenger_match.dart';
import 'saved_route.dart';
import 'trip.dart';

abstract interface class TripRepository {
  Future<List<Trip>> loadTrips();
  Future<void> publish(NewTrip trip);
  Future<void> cancel(String tripId);
  Future<List<PassengerMatch>> loadPassengers(String tripId);
  Future<List<SavedRoute>> loadSavedRoutes();
  Future<void> saveRoute(SavedRoute route);
}
