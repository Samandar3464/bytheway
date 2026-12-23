package uz.bytheway.trip.infrastructure;

import java.net.URI;
import java.net.http.HttpClient;
import java.time.Duration;
import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.stream.Collectors;
import org.locationtech.jts.geom.Coordinate;
import org.locationtech.jts.geom.LineString;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.Leg;
import uz.bytheway.trip.application.RoutePlanner;
import uz.bytheway.trip.domain.PlannedRoute;

@Component
class OsrmRoutePlanner implements RoutePlanner {

    private static final Logger log = LoggerFactory.getLogger(OsrmRoutePlanner.class);
    private static final String ROUTE =
            "/route/v1/driving/{startLon},{startLat};{endLon},{endLat}?overview=full&geometries=geojson&radiuses={radius};{radius}";

    private static final String TABLE = "/table/v1/driving/%s?annotations=distance";

    private final RestClient client;
    private final String baseUrl;
    private final int maxRoadDistanceMeters;

    OsrmRoutePlanner(OsrmProperties properties) {
        HttpClient http =
                HttpClient.newBuilder().connectTimeout(properties.connectTimeout()).build();
        JdkClientHttpRequestFactory requests = new JdkClientHttpRequestFactory(http);
        requests.setReadTimeout(properties.readTimeout());
        baseUrl = properties.url().toString();
        client = RestClient.builder().baseUrl(baseUrl).requestFactory(requests).build();
        maxRoadDistanceMeters = properties.maxRoadDistanceMeters();
    }

    @Override
    public PlannedRoute plan(GeoPoint start, GeoPoint end) {
        OsrmRoute best = request(start, end).routes().getFirst();
        int distance = Math.toIntExact(Math.round(best.distance()));
        long seconds = Math.round(best.duration());
        if (distance == 0 || seconds == 0) {
            throw routeNotFound();
        }
        return new PlannedRoute(
                toLine(best.geometry().coordinates()), distance, Duration.ofSeconds(seconds));
    }

    @Override
    public List<Integer> distancesThrough(GeoPoint start, GeoPoint end, List<Leg> legs) {
        List<GeoPoint> points = new ArrayList<>(List.of(start, end));
        legs.forEach(leg -> {
            points.add(leg.pickup());
            points.add(leg.dropoff());
        });
        List<List<Double>> matrix = distances(points);
        if (matrix.isEmpty()) {
            return List.of();
        }
        List<Integer> totals = new ArrayList<>();
        for (int pickup = 2; pickup < points.size(); pickup += 2) {
            int dropoff = pickup + 1;
            totals.add(
                    sum(
                            matrix.get(0).get(pickup),
                            matrix.get(pickup).get(dropoff),
                            matrix.get(dropoff).get(1)));
        }
        return totals;
    }

    private List<List<Double>> distances(List<GeoPoint> points) {
        String path =
                points.stream()
                        .map(point -> degrees(point.lon()) + "," + degrees(point.lat()))
                        .collect(Collectors.joining(";"));
        try {
            OsrmTable table =
                    client.get()
                            .uri(URI.create(baseUrl + TABLE.formatted(path)))
                            .retrieve()
                            .body(OsrmTable.class);
            return table == null ? List.of() : table.distances();
        } catch (RestClientException exception) {
            log.warn("OSRM masofalarni bermadi: {}", exception.getClass().getSimpleName());
            return List.of();
        }
    }

    private static Integer sum(Double... parts) {
        double total = 0;
        for (Double part : parts) {
            if (part == null) {
                return null;
            }
            total += part;
        }
        return Math.toIntExact(Math.round(total));
    }

    private OsrmResponse request(GeoPoint start, GeoPoint end) {
        try {
            OsrmResponse response =
                    client.get()
                            .uri(
                                    ROUTE,
                                    degrees(start.lon()),
                                    degrees(start.lat()),
                                    degrees(end.lon()),
                                    degrees(end.lat()),
                                    maxRoadDistanceMeters,
                                    maxRoadDistanceMeters)
                            .retrieve()
                            .body(OsrmResponse.class);
            if (response != null) {
                return response;
            }
            log.warn("OSRM bo'sh javob qaytardi");
        } catch (HttpClientErrorException.BadRequest exception) {
            // OSRM "yo'l yo'q" va "nuqta yo'ldan uzoq" holatlarini 400 bilan qaytaradi
            throw routeNotFound();
        } catch (RestClientException exception) {
            // Xato matnida so'rov manzili, ya'ni koordinatalar bor, shuning uchun u yozilmaydi
            log.warn("OSRM javob bermadi: {}", exception.getClass().getSimpleName());
        }
        throw new BusinessException(
                BusinessException.Kind.UNAVAILABLE,
                "ROUTING_UNAVAILABLE",
                "Marshrut hisobi vaqtincha ishlamayapti, birozdan keyin urinib ko'ring");
    }

    private static String degrees(double value) {
        return String.format(Locale.ROOT, "%.6f", value);
    }

    private static LineString toLine(List<List<Double>> coordinates) {
        Coordinate[] points =
                coordinates.stream()
                        .map(pair -> new Coordinate(pair.get(0), pair.get(1)))
                        .toArray(Coordinate[]::new);
        return GeoPoint.GEOMETRY.createLineString(points);
    }

    private static BusinessException routeNotFound() {
        return new BusinessException(
                BusinessException.Kind.INVALID,
                "ROUTE_NOT_FOUND",
                "Bu ikki nuqta orasida mashina yo'li topilmadi");
    }

    private record OsrmTable(List<List<Double>> distances) {}

    private record OsrmResponse(List<OsrmRoute> routes) {}

    private record OsrmRoute(double distance, double duration, OsrmGeometry geometry) {}

    private record OsrmGeometry(List<List<Double>> coordinates) {}
}
