package uz.bytheway.trip.infrastructure;

import java.util.List;
import java.util.Locale;
import java.util.Objects;
import java.util.Optional;
import java.util.regex.Pattern;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.application.PlaceNames;

/** Ko'cha nomini marshrut hisoblaydigan OpenStreetMap xaritasining o'zidan oladi. */
@Component
class OsrmPlaceNames implements PlaceNames {

    private static final Logger log = LoggerFactory.getLogger(OsrmPlaceNames.class);
    private static final String NEAREST = "/nearest/v1/driving/{point}?number={roads}";

    private static final Pattern APOSTROPHE = Pattern.compile("[\\u2018\\u2019\\u02BB\\u02BC`]");
    private static final Pattern INVISIBLE = Pattern.compile("\\p{Cf}");

    private final RestClient client;
    private final OsrmProperties.PlaceName limits;

    OsrmPlaceNames(OsrmProperties properties) {
        client = OsrmHttp.client(properties);
        limits = properties.placeName();
    }

    @Override
    public Optional<String> nearestStreet(GeoPoint point) {
        try {
            NearestRoads found =
                    client.get()
                            .uri(
                                    NEAREST,
                                    String.format(
                                            Locale.ROOT, "%.6f,%.6f", point.lon(), point.lat()),
                                    limits.roadsToCheck())
                            .retrieve()
                            .body(NearestRoads.class);
            return found == null ? Optional.empty() : firstNamed(found.waypoints());
        } catch (RestClientException exception) {
            // Xato matnida so'rov manzili, ya'ni koordinata bor, shuning uchun u yozilmaydi
            log.warn("OSRM ko'cha nomini bermadi: {}", exception.getClass().getSimpleName());
            return Optional.empty();
        }
    }

    /** Hovli yo'llarining nomi yo'q, shuning uchun eng yaqin yo'lning o'zi yetarli emas. */
    private Optional<String> firstNamed(List<Road> roads) {
        return roads.stream()
                .filter(road -> road.distance() <= limits.maxDistanceMeters())
                .map(Road::name)
                .filter(Objects::nonNull)
                .map(OsrmPlaceNames::tidy)
                .filter(name -> !name.isEmpty())
                .findFirst();
    }

    /** Xaritani ko'p odam to'ldirgan: apostrof har xil, orasida ko'rinmas belgilar uchraydi. */
    private static String tidy(String name) {
        return INVISIBLE.matcher(APOSTROPHE.matcher(name).replaceAll("'")).replaceAll("").strip();
    }

    private record NearestRoads(List<Road> waypoints) {}

    private record Road(String name, double distance) {}
}
