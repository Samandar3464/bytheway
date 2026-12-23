package uz.bytheway;

import java.time.Duration;
import java.util.List;
import org.locationtech.jts.geom.Coordinate;
import org.locationtech.jts.geom.LineString;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.Leg;
import uz.bytheway.trip.application.RoutePlanner;
import uz.bytheway.trip.domain.PlannedRoute;

/** OSRM o'rnini bosadi: ikki nuqta orasidagi yo'l doim to'g'ri chiziq va 20 daqiqa. */
public class StraightRoads implements RoutePlanner {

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
    public List<Integer> distancesThrough(GeoPoint start, GeoPoint end, List<Leg> legs) {
        return legs.stream()
                .map(leg ->
                        plan(start, leg.pickup()).distanceMeters()
                                + plan(leg.pickup(), leg.dropoff()).distanceMeters()
                                + plan(leg.dropoff(), end).distanceMeters())
                .toList();
    }
}
