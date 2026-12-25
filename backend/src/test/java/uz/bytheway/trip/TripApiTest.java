package uz.bytheway.trip;

import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.Instant;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;
import uz.bytheway.StraightRoads;

@IntegrationTest
class TripApiTest {

    private static final String TRIPS = "/api/v1/trips";
    private static final String SAVED_ROUTES = "/api/v1/saved-routes";

    @Autowired ApiClient api;
    @Autowired JdbcClient jdbc;

    private Session driver;

    @BeforeEach
    void login() throws Exception {
        driver = api.loginApprovedDriver();
    }

    @Test
    void approvedDriverPublishesTripWithOwnPrice() throws Exception {
        api.post(driver, TRIPS, trip("3", "2.5", "15000", inOneHour()))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.status").value("PLANNED"))
                .andExpect(jsonPath("$.radiusKm").value(2.5))
                .andExpect(jsonPath("$.pricePerPerson").value(15000))
                .andExpect(jsonPath("$.start.lat").value(41.30));

        api.get(driver, TRIPS)
                .andExpect(jsonPath("$.total").value(1))
                .andExpect(jsonPath("$.items[0].seats").value(3));
    }

    @Test
    void usesDefaultRadiusWhenDriverDoesNotSetIt() throws Exception {
        api.post(driver, TRIPS, trip("3", "null", "15000", inOneHour()))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.radiusKm").value(1.0));
    }

    @Test
    void changedRadiusLimitWorksWithoutRestart() throws Exception {
        setMaxRadius(12);
        try {
            api.get(driver, "/api/v1/driver-radius")
                    .andExpect(jsonPath("$.minKm").value(0.5))
                    .andExpect(jsonPath("$.maxKm").value(12.0))
                    .andExpect(jsonPath("$.defaultKm").value(1.0));
            api.post(driver, TRIPS, trip("3", "11", "15000", inOneHour()))
                    .andExpect(status().isCreated());
        } finally {
            setMaxRadius(10);
        }
    }

    private void setMaxRadius(int km) {
        jdbc.sql("update app_settings set value = ? where name = 'driver_radius_max_km'")
                .param(km)
                .update();
    }

    @Test
    void unapprovedDriverCannotPublish() throws Exception {
        api.post(api.loginNewUser(), TRIPS, trip("3", "1", "15000", inOneHour()))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("DRIVER_NOT_APPROVED"));
    }

    @ParameterizedTest
    @CsvSource({
        "5, 1, 15000, SEATS_EXCEED_VEHICLE",
        "3, 0.4, 15000, RADIUS_OUT_OF_RANGE",
        "3, 10.1, 15000, RADIUS_OUT_OF_RANGE",
        "0, 1, 15000, VALIDATION_FAILED",
        "3, 1, -1, VALIDATION_FAILED"
    })
    void rejectsInvalidTerms(String seats, String radius, String price, String code)
            throws Exception {
        api.post(driver, TRIPS, trip(seats, radius, price, inOneHour()))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value(code));
    }

    @Test
    void rejectsDepartureInPast() throws Exception {
        api.post(driver, TRIPS, trip("3", "1", "15000", Instant.now().minus(Duration.ofHours(1))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("DEPARTURE_IN_PAST"));
    }

    @Test
    void onlyOwnerCancelsTripAndOnlyOnce() throws Exception {
        String id = ApiClient.idOf(api.post(driver, TRIPS, trip("3", "1", "15000", inOneHour())));
        String cancel = TRIPS + "/" + id + "/cancel";

        api.post(api.loginApprovedDriver(), cancel, "")
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("TRIP_NOT_FOUND"));
        api.post(driver, cancel, "")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("CANCELLED"));
        api.post(driver, cancel, "")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TRIP_CLOSED"));
    }

    @Test
    void savedRouteBelongsOnlyToItsOwner() throws Exception {
        String body =
                """
                {"name":" Ishga ","start":{"lat":41.3,"lon":69.2},"end":{"lat":41.3,"lon":69.3},
                 "radiusKm":2,"seats":3,"pricePerPerson":12000}
                """;
        String id =
                ApiClient.idOf(
                        api.post(driver, SAVED_ROUTES, body).andExpect(status().isCreated()));
        Session stranger = api.loginNewUser();

        api.get(driver, SAVED_ROUTES)
                .andExpect(jsonPath("$.items[0].name").value("Ishga"))
                .andExpect(jsonPath("$.items[0].radiusKm").value(2.0))
                .andExpect(jsonPath("$.items[0].seats").value(3))
                .andExpect(jsonPath("$.items[0].pricePerPerson").value(12000));
        api.get(stranger, SAVED_ROUTES).andExpect(jsonPath("$.total").value(0));

        api.delete(stranger, SAVED_ROUTES + "/" + id)
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("SAVED_ROUTE_NOT_FOUND"));
        api.delete(driver, SAVED_ROUTES + "/" + id).andExpect(status().isNoContent());
        api.get(driver, SAVED_ROUTES).andExpect(jsonPath("$.total").value(0));
    }

    @Test
    void namesThePointOnTheMap() throws Exception {
        api.post(driver, "/api/v1/place-names", "{\"lat\":41.3,\"lon\":69.2}")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.name").value(StraightRoads.STREET))
                .andExpect(jsonPath("$.complete").value(true));
        api.post(driver, "/api/v1/place-names", "{\"lat\":41.3}")
                .andExpect(status().isBadRequest());
    }

    private static Instant inOneHour() {
        return Instant.now().plus(Duration.ofHours(1));
    }

    private static String trip(String seats, String radiusKm, String price, Instant departAt) {
        return """
        {"start":{"lat":41.30,"lon":69.20},"end":{"lat":41.30,"lon":69.30},
         "departAt":"%s","seats":%s,"radiusKm":%s,"pricePerPerson":%s}
        """
                .formatted(departAt, seats, radiusKm, price);
    }
}
