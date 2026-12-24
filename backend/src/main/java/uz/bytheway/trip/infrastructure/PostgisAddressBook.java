package uz.bytheway.trip.infrastructure;

import java.util.Optional;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.application.AddressBook;

@Component
class PostgisAddressBook implements AddressBook {

    /**
     * Nuqta ichida turgan joygacha masofa 0. Ichma-ich joylardan kichigi aniqroq: bozor ichidagi
     * do'kon bozorning o'zidan oldin turadi.
     */
    private static final String NEAREST =
            """
            select street, house_number, name
            from map_places
            where %s is not null
              and ST_DWithin(area, ST_MakePoint(:lon, :lat)::geography, :meters)
            order by ST_Distance(area, ST_MakePoint(:lon, :lat)::geography), ST_Area(area)
            limit 1
            """;

    private static final String NEAREST_NUMBERED = NEAREST.formatted("house_number");
    private static final String NEAREST_NAMED = NEAREST.formatted("name");

    private final JdbcClient jdbc;
    private final int maxDistanceMeters;

    PostgisAddressBook(JdbcClient jdbc, MapPlacesProperties properties) {
        this.jdbc = jdbc;
        this.maxDistanceMeters = properties.maxDistanceMeters();
    }

    @Override
    public Address find(GeoPoint point) {
        Optional<MapPlace> building = nearest(NEAREST_NUMBERED, point);
        return new Address(
                building.map(MapPlace::street).orElse(null),
                building.map(MapPlace::houseNumber).orElse(null),
                nearest(NEAREST_NAMED, point).map(MapPlace::name).orElse(null));
    }

    private Optional<MapPlace> nearest(String query, GeoPoint point) {
        return jdbc.sql(query)
                .param("lon", point.lon())
                .param("lat", point.lat())
                .param("meters", maxDistanceMeters)
                .query(MapPlace.class)
                .optional();
    }

    private record MapPlace(String street, String houseNumber, String name) {}
}
