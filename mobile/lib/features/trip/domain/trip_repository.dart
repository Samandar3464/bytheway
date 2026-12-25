import '../../../core/map/geo_point.dart';
import 'passenger_match.dart';
import 'radius_limits.dart';
import 'saved_route.dart';
import 'trip.dart';

abstract interface class TripRepository {
  Future<List<Trip>> loadTrips();
  Future<RadiusLimits> loadRadiusLimits();
  Future<void> publish(NewTrip trip);
  Future<void> cancel(String tripId);
  Future<void> start(String tripId);
  Future<void> complete(String tripId);
  Future<void> reportLocation(String tripId, GeoPoint point);
  Future<List<PassengerMatch>> loadPassengers(String tripId);
  Future<List<SavedRoute>> loadSavedRoutes();
  Future<void> saveRoute(NewSavedRoute route);
  Future<void> deleteSavedRoute(String routeId);
}
