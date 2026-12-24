package uz.bytheway.trip.infrastructure;

import java.util.Optional;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.application.AddressBook;

@Component
class PostgisAddressBook implements AddressBook {

    /** Nuqta ichida turgan binogacha masofa 0. */
    private static final String NEAREST_NUMBERED =
            """
            select street, house_number, name
            from map_places
            where house_number is not null
              and ST_DWithin(area, ST_MakePoint(:lon, :lat)::geography, :meters)
            order by ST_Distance(area, ST_MakePoint(:lon, :lat)::geography), ST_Area(area)
            limit 1
            """;

    /**
     * Do'kon xaritada ko'pincha bitta nuqta, atrofidagi bozor esa butun maydon. Yaqin nuqta shu
     * do'konning ichi deb olinadi, ichma-ich joylardan esa kichigi, ya'ni aniqrog'i tanlanadi.
     */
    private static final String NEAREST_NAMED =
            """
            select street, house_number, name
            from (
                select street, house_number, name, ST_Area(area) as size,
                       ST_Distance(area, ST_MakePoint(:lon, :lat)::geography) as distance,
                       case when ST_Dimension(area::geometry) = 0 then :pointRadius else 0 end
                           as radius
                from map_places
                where name is not null
                  and length(name) <= :longestName
                  and ST_DWithin(area, ST_MakePoint(:lon, :lat)::geography, :meters)) p
            order by greatest(0, distance - radius), size, distance
            limit 1
            """;

    private final JdbcClient jdbc;
    private final MapPlacesProperties limits;

    PostgisAddressBook(JdbcClient jdbc, MapPlacesProperties limits) {
        this.jdbc = jdbc;
        this.limits = limits;
    }

    @Override
    public Address find(GeoPoint point) {
        Optional<MapPlace> building =
                around(NEAREST_NUMBERED, point).query(MapPlace.class).optional();
        Optional<MapPlace> landmark =
                around(NEAREST_NAMED, point)
                        .param("pointRadius", limits.pointRadiusMeters())
                        .param("longestName", limits.longestName())
                        .query(MapPlace.class)
                        .optional();
        return new Address(
                building.map(MapPlace::street).orElse(null),
                building.map(MapPlace::houseNumber).orElse(null),
                landmark.map(MapPlace::name).orElse(null));
    }

    private JdbcClient.StatementSpec around(String query, GeoPoint point) {
        return jdbc.sql(query)
                .param("lon", point.lon())
                .param("lat", point.lat())
                .param("meters", limits.maxDistanceMeters());
    }

    private record MapPlace(String street, String houseNumber, String name) {}
}
