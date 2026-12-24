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

/**
 * Safar 41.30 kenglik bo'ylab g'arbdan sharqqa, 69.20 dan 69.30 gacha boradi (taxminan 8,4 km).
 * Kenglikdagi 0.01 daraja taxminan 1,1 km.
 */
@IntegrationTest
class MatchingApiTest {

    private static final double ROAD = 41.30;

    @Autowired ApiClient api;
    @Autowired JdbcClient jdbc;

    private Session driver;
    private Session passenger;
    private Instant departure;

    @BeforeEach
    void prepare() throws Exception {
        jdbc.sql("update trips set status = 'CANCELLED'").update();
        driver = api.loginApprovedDriver();
        passenger = api.loginNewUser();
        departure = Instant.now().plus(Duration.ofHours(5)).truncatedTo(ChronoUnit.SECONDS);
    }

    @Test
    void findsPassengerPointsAlongTheWay() throws Exception {
        String trip = publish(1, 15_000, departure);

        matches(request(ROAD + 0.005, 69.22, ROAD - 0.005, 69.27))
                .andExpect(jsonPath("$.items[*].tripId", contains(trip)))
                .andExpect(jsonPath("$.items[0].driverName").value("Ali"))
                .andExpect(jsonPath("$.items[0].vehicleModel").value("Cobalt"))
                .andExpect(jsonPath("$.items[0].phone").doesNotExist())
                .andExpect(jsonPath("$.items[0].plate").doesNotExist());
    }

    @Test
    void showsWhereDriverIsOnlyToMatchingPassenger() throws Exception {
        String trip = publish(1, 15_000, departure);
        String matching = place(request(ROAD, 69.22, ROAD, 69.27), trip);

        api.get(passenger, matching)
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.driver.onTheWay").value(false))
                .andExpect(jsonPath("$.driver.location.lon").value(69.20))
                .andExpect(jsonPath("$.pickup.lon").value(69.22));
        api.get(api.loginNewUser(), matching).andExpect(status().isNotFound());
        api.get(passenger, place(request(ROAD, 69.27, ROAD, 69.22), trip))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("TRIP_NOT_MATCHING"));
    }

    private static String place(String request, String trip) {
        return "/api/v1/ride-requests/" + request + "/matches/" + trip + "/driver-place";
    }

    @Test
    void showsPhotoOfDriver() throws Exception {
        publish(1, 15_000, departure);
        String request = request(ROAD, 69.22, ROAD, 69.27);
        matches(request).andExpect(jsonPath("$.items[0].driverPhotoId").isEmpty());

        String photoId = api.uploadPhoto(driver);

        matches(request).andExpect(jsonPath("$.items[0].driverPhotoId").value(photoId));
    }

    @Test
    void hidesTripWhenPickupOrDropoffIsOutsideRadius() throws Exception {
        publish(1, 15_000, departure);

        assertNoMatches(request(ROAD + 0.02, 69.22, ROAD, 69.27));
        assertNoMatches(request(ROAD, 69.22, ROAD + 0.02, 69.27));
    }

    @Test
    void widerDriverRadiusReachesTheSamePassenger() throws Exception {
        String trip = publish(3, 15_000, departure);

        matches(request(ROAD + 0.02, 69.22, ROAD, 69.27))
                .andExpect(jsonPath("$.items[*].tripId", contains(trip)));
    }

    @Test
    void hidesOppositeDirection() throws Exception {
        publish(1, 15_000, departure);

        assertNoMatches(request(ROAD, 69.27, ROAD, 69.22));
    }

    @Test
    void differentPriceOnlyLowersThePosition() throws Exception {
        String expensive = publish(1, 90_000, departure);
        String affordable = publish(1, 9_000, departure);

        matches(request(ROAD, 69.22, ROAD, 69.27))
                .andExpect(jsonPath("$.items[*].tripId", contains(affordable, expensive)));
    }

    @Test
    void comparesTimeAtThePickupPointNotAtTheStart() throws Exception {
        // Yo'l o'rtasiga mashina jo'nagandan 12 daqiqa keyin keladi
        String early = publish(1, 15_000, departure.minus(Duration.ofMinutes(15)));
        publish(1, 15_000, departure);

        matches(request(ROAD, 69.25, ROAD, 69.29))
                .andExpect(jsonPath("$.items[*].tripId", contains(early)));
    }

    @Test
    void hidesTripWithoutEnoughSeats() throws Exception {
        publish(1, 15_000, departure);

        assertNoMatches(request(passenger, ROAD, 69.22, ROAD, 69.27, 4));
    }

    @Test
    void hidesCancelledAndOwnTrips() throws Exception {
        String trip = publish(1, 15_000, departure);

        api.get(driver, matchesPath(request(driver, ROAD, 69.22, ROAD, 69.27, 1)))
                .andExpect(jsonPath("$.items", empty()));
        api.post(driver, "/api/v1/trips/" + trip + "/cancel", "").andExpect(status().isOk());
        assertNoMatches(request(ROAD, 69.22, ROAD, 69.27));
    }

    @Test
    void onlyOwnerOfOpenRequestSeesMatches() throws Exception {
        String request = request(ROAD, 69.22, ROAD, 69.27);

        api.get(driver, matchesPath(request)).andExpect(status().isNotFound());
        api.post(passenger, "/api/v1/ride-requests/" + request + "/cancel", "");
        matches(request)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("RIDE_REQUEST_CLOSED"));
    }

    @Test
    void splitsMatchesIntoPages() throws Exception {
        publish(1, 9_000, departure);
        String second = publish(1, 90_000, departure);
        String path = matchesPath(request(ROAD, 69.22, ROAD, 69.27));

        api.get(passenger, path + "?page=1&size=1")
                .andExpect(jsonPath("$.total").value(2))
                .andExpect(jsonPath("$.items[*].tripId", contains(second)));
    }

    private String publish(double radiusKm, long price, Instant departAt) throws Exception {
        String body =
                """
                {"start":{"lat":41.30,"lon":69.20},"end":{"lat":41.30,"lon":69.30},
                 "departAt":"%s","seats":3,"radiusKm":%s,"pricePerPerson":%d}
                """
                        .formatted(departAt, radiusKm, price);
        return ApiClient.idOf(
                api.post(driver, "/api/v1/trips", body).andExpect(status().isCreated()));
    }

    private String request(double fromLat, double fromLon, double toLat, double toLon)
            throws Exception {
        return request(passenger, fromLat, fromLon, toLat, toLon, 1);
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

    private ResultActions matches(String requestId) throws Exception {
        return api.get(passenger, matchesPath(requestId));
    }

    private void assertNoMatches(String requestId) throws Exception {
        matches(requestId).andExpect(status().isOk()).andExpect(jsonPath("$.items", empty()));
    }

    private static String matchesPath(String requestId) {
        return "/api/v1/ride-requests/" + requestId + "/matches";
    }
}
