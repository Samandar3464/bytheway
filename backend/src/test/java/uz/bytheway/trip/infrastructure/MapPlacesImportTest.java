package uz.bytheway.trip.infrastructure;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.attribute.FileTime;
import java.time.Instant;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import uz.bytheway.IntegrationTest;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.application.AddressBook.Address;

@IntegrationTest
class MapPlacesImportTest {

    private static final Instant YESTERDAY = Instant.parse("2026-12-23T03:44:00.123456789Z");
    private static final Address NOTHING = new Address(null, null, null);

    private static final String BUILDING =
            """
            {"type":"Feature","id":"a20","geometry":{"type":"MultiPolygon","coordinates":[[[[69.2,41.3],[69.201,41.3],[69.201,41.3005],[69.2,41.3005],[69.2,41.3]]]]},"properties":{"building":"yes","addr:housenumber":"12A","addr:street":"Oybek ko‘chasi","name":"Compass Mall"}}
            """;

    @Autowired MapPlacesImport places;
    @Autowired PostgisAddressBook addresses;
    @Autowired JdbcClient jdbc;
    @TempDir Path folder;

    @BeforeEach
    @AfterEach
    void forgetPlaces() {
        jdbc.sql("delete from map_places").update();
        jdbc.sql("delete from map_places_source").update();
    }

    @Test
    void findsBuildingAroundThePoint() throws Exception {
        load(YESTERDAY, BUILDING);

        assertThat(addresses.find(new GeoPoint(41.3002, 69.2005)))
                .isEqualTo(new Address("Oybek ko'chasi", "12A", "Compass Mall"));
        // Devordan taxminan 17 m va 42 m
        assertThat(addresses.find(new GeoPoint(41.3002, 69.2012)).houseNumber()).isEqualTo("12A");
        assertThat(addresses.find(new GeoPoint(41.3002, 69.2015))).isEqualTo(NOTHING);
    }

    @Test
    void prefersSmallestPlaceAroundThePoint() throws Exception {
        load(
                YESTERDAY,
                BUILDING,
                """
                {"type":"Feature","id":"a30","geometry":{"type":"Polygon","coordinates":[[[69.2,41.3],[69.2004,41.3],[69.2004,41.3005],[69.2,41.3005],[69.2,41.3]]]},"properties":{"shop":"supermarket","name":"Korzinka"}}
                """,
                point("n1", 69.2006, "\"office\":\"company\",\"name\":\"Uztelecom\""));

        assertThat(addresses.find(new GeoPoint(41.3002, 69.2002)).landmark()).isEqualTo("Korzinka");
        assertThat(addresses.find(new GeoPoint(41.3002, 69.2008)).landmark())
                .isEqualTo("Compass Mall");
    }

    @Test
    void shopMarkedByPointWinsOverBuildingAroundIt() throws Exception {
        String advertisement = "Eng arzon narxlar ".repeat(5);
        load(
                YESTERDAY,
                BUILDING,
                point("n1", 69.2003, "\"shop\":\"supermarket\",\"name\":\"Korzinka\""),
                point("n2", 69.2007, "\"shop\":\"kiosk\",\"name\":\"" + advertisement + "\""));

        // Do'kon belgisidan taxminan 8 m
        assertThat(addresses.find(new GeoPoint(41.3002, 69.2004)))
                .isEqualTo(new Address("Oybek ko'chasi", "12A", "Korzinka"));
        assertThat(addresses.find(new GeoPoint(41.3002, 69.2007)).landmark())
                .isEqualTo("Compass Mall");
    }

    @Test
    void prefersUzbekNameAndSkipsWhatIsNotLandmark() throws Exception {
        load(
                YESTERDAY,
                point("n1", 69.2, "\"place\":\"suburb\",\"name\":\"Chilonzor\""),
                point("n2", 69.2, "\"amenity\":\"atm\",\"name\":\"Bankomat\""),
                point(
                        "n3",
                        69.2001,
                        "\"amenity\":\"bank\",\"name\":\"Банк\",\"name:uz\":\"Xalq banki\""));

        assertThat(addresses.find(new GeoPoint(41.3002, 69.2)).landmark()).isEqualTo("Xalq banki");
    }

    @Test
    void busStopDoesNotNameTheBuildingBesideIt() throws Exception {
        load(
                YESTERDAY,
                BUILDING,
                point("n1", 69.2005, "\"public_transport\":\"platform\",\"name\":\"Poliklinika\""),
                point("n2", 69.3, "\"public_transport\":\"station\",\"name\":\"Chilonzor\""));

        assertThat(addresses.find(new GeoPoint(41.3002, 69.2005)).landmark())
                .isEqualTo("Compass Mall");
        assertThat(addresses.find(new GeoPoint(41.3002, 69.3)).landmark()).isEqualTo("Chilonzor");
    }

    @Test
    void newerFileReplacesOldPlaces() throws Exception {
        load(YESTERDAY, BUILDING);
        load(YESTERDAY, point("n1", 69.3, "\"shop\":\"mall\",\"name\":\"Yuklanmaydi\""));
        assertThat(addresses.find(new GeoPoint(41.3002, 69.3))).isEqualTo(NOTHING);

        load(
                YESTERDAY.plusSeconds(60),
                point("n1", 69.3, "\"shop\":\"mall\",\"name\":\"Yangi bozor\""));
        assertThat(addresses.find(new GeoPoint(41.3002, 69.3)).landmark()).isEqualTo("Yangi bozor");
        assertThat(addresses.find(new GeoPoint(41.3002, 69.2005))).isEqualTo(NOTHING);
    }

    @Test
    void brokenFileKeepsOldPlaces() throws Exception {
        load(YESTERDAY, BUILDING);

        assertThatThrownBy(() -> load(YESTERDAY.plusSeconds(60), "{\"type\":\"Feature\""))
                .isInstanceOf(RuntimeException.class);

        assertThat(addresses.find(new GeoPoint(41.3002, 69.2005)).houseNumber()).isEqualTo("12A");
    }

    private void load(Instant modifiedAt, String... features) throws IOException {
        Path file = Files.writeString(folder.resolve("places.geojsonl"), lines(features));
        Files.setLastModifiedTime(file, FileTime.from(modifiedAt));
        places.load(file);
    }

    private static String lines(String... features) {
        StringBuilder lines = new StringBuilder();
        for (String feature : features) {
            lines.append(feature.strip()).append('\n');
        }
        return lines.toString();
    }

    private static String point(String id, double lon, String tags) {
        return """
        {"type":"Feature","id":"%s","geometry":{"type":"Point","coordinates":[%s,41.3002]},"properties":{%s}}
        """
                .formatted(id, lon, tags);
    }
}
