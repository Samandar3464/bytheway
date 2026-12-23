package uz.bytheway.matching;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;

/** Safar 41.30 kenglik bo'ylab 69.20 dan 69.30 gacha, radiusi 1 km. */
@IntegrationTest
class PassengerMatchingApiTest {

    private static final double ROAD = 41.30;

    @Autowired ApiClient api;
    @Autowired JdbcClient jdbc;

    private Session driver;
    private Session passenger;
    private Instant departure;
    private String trip;

    @BeforeEach
    void prepare() throws Exception {
        jdbc.sql("update ride_requests set status = 'CANCELLED' where status = 'OPEN'").update();
        driver = api.loginApprovedDriver();
        passenger = api.loginNewUser();
        departure = Instant.now().plus(Duration.ofHours(5)).truncatedTo(ChronoUnit.SECONDS);
        trip = publish();
    }

    @Test
    void showsPassengerWithExtraDistanceButWithoutPhone() throws Exception {
        String near = request(passenger, ROAD, 69.22, ROAD, 69.27, 1);
        String farther = request(passenger, ROAD + 0.005, 69.22, ROAD, 69.27, 1);

        matches()
                .andExpect(jsonPath("$.items[*].rideRequestId", contains(near, farther)))
                .andExpect(jsonPath("$.items[0].passengerName").value("Ali"))
                .andExpect(jsonPath("$.items[0].pricePerPerson").value(10_000))
                .andExpect(jsonPath("$.items[0].pickup.lon").value(69.22))
                .andExpect(jsonPath("$.items[0].phone").doesNotExist())
                .andExpect(jsonPath("$.items[1].extraDistanceMeters").isNumber());
    }

    @Test
    void hidesPassengersOutsideRadiusOrInOppositeDirection() throws Exception {
        request(passenger, ROAD + 0.02, 69.22, ROAD, 69.27, 1);
        request(passenger, ROAD, 69.22, ROAD + 0.02, 69.27, 1);
        request(passenger, ROAD, 69.27, ROAD, 69.22, 1);

        matches().andExpect(jsonPath("$.items", empty()));
    }

    @Test
    void hidesLargePartyAndOwnRequest() throws Exception {
        request(passenger, ROAD, 69.22, ROAD, 69.27, 4);
        request(driver, ROAD, 69.22, ROAD, 69.27, 1);

        matches().andExpect(jsonPath("$.items", empty()));
    }

    @Test
    void onlyOwnerOfOpenTripSeesPassengers() throws Exception {
        api.get(passenger, path()).andExpect(status().isNotFound());
        api.post(driver, "/api/v1/trips/" + trip + "/cancel", "");
        matches()
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("TRIP_CLOSED"));
    }

    private ResultActions matches() throws Exception {
        return api.get(driver, path());
    }

    private String path() {
        return "/api/v1/trips/" + trip + "/matches";
    }

    private String publish() throws Exception {
        String body =
                """
                {"start":{"lat":41.30,"lon":69.20},"end":{"lat":41.30,"lon":69.30},
                 "departAt":"%s","seats":3,"radiusKm":1,"pricePerPerson":15000}
                """
                        .formatted(departure);
        return ApiClient.idOf(api.post(driver, "/api/v1/trips", body));
    }

    private String request(
            Session owner, double fromLat, double fromLon, double toLat, double toLon, int people)
            throws Exception {
        String body =
                """
                {"pickup":{"lat":%s,"lon":%s},"dropoff":{"lat":%s,"lon":%s},
                 "departAt":"%s","partySize":%d,"pricePerPerson":10000}
                """
                        .formatted(fromLat, fromLon, toLat, toLon, departure, people);
        return ApiClient.idOf(
                api.post(owner, "/api/v1/ride-requests", body).andExpect(status().isCreated()));
    }
}
