package uz.bytheway;

import java.time.Duration;
import java.util.List;
import java.util.Optional;
import org.locationtech.jts.geom.Coordinate;
import org.locationtech.jts.geom.LineString;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.Leg;
import uz.bytheway.trip.application.PlaceNames;
import uz.bytheway.trip.application.RoutePlanner;
import uz.bytheway.trip.domain.PlannedRoute;

/** OSRM o'rnini bosadi: yo'l doim to'g'ri chiziq va 20 daqiqa, ko'cha doim bitta. */
public class StraightRoads implements RoutePlanner, PlaceNames {

    public static final String STREET = "Amir Temur ko'chasi";
    public static final Duration DURATION = Duration.ofMinutes(20);
    private static final double METERS_IN_DEGREE = 111_000;

    @Override
    public PlannedRoute plan(GeoPoint start, GeoPoint end) {
        LineString path =
                GeoPoint.GEOMETRY.createLineString(
                        new Coordinate[] {
                            start.toPoint().getCoordinate(), end.toPoint().getCoordinate()
                        });
        return new PlannedRoute(path, (int) (path.getLength() * METERS_IN_DEGREE), DURATION);
    }

    @Override
    public Optional<String> nearestStreet(GeoPoint point) {
        return Optional.of(STREET);
    }

    @Override
    public List<Integer> distancesThrough(GeoPoint start, GeoPoint end, List<Leg> legs) {
        return legs.stream()
                .map(leg ->
                        plan(start, leg.pickup()).distanceMeters()
                                + plan(leg.pickup(), leg.dropoff()).distanceMeters()
                                + plan(leg.dropoff(), end).distanceMeters())
                .toList();
    }
}
