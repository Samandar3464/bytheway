package uz.bytheway.feedback;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.time.Duration;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;

@IntegrationTest
class RatingApiTest {

    @Autowired ApiClient api;
    @Autowired JdbcClient jdbc;

    private Session driver;
    private Session passenger;

    @BeforeEach
    void prepare() throws Exception {
        jdbc.sql("update trips set status = 'CANCELLED'").update();
        jdbc.sql("update ride_requests set status = 'CANCELLED' where status = 'OPEN'").update();
        driver = api.loginApprovedDriver();
        passenger = api.loginNewUser();
    }

    @Test
    void bothSidesRateEachOtherOnce() throws Exception {
        String booking = completedRide(driver);

        rate(passenger, booking, 4).andExpect(status().isNoContent());
        rate(driver, booking, 5).andExpect(status().isNoContent());
        rate(passenger, booking, 1)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("ALREADY_RATED"));

        api.get(driver, "/api/v1/ratings/mine")
                .andExpect(jsonPath("$.rating.average").value(4.0))
                .andExpect(jsonPath("$.rating.count").value(1));
        api.get(passenger, "/api/v1/ratings/mine")
                .andExpect(jsonPath("$.rating.average").value(5.0));
    }

    @Test
    void onlyParticipantsRateAndOnlyAfterTheRide() throws Exception {
        String booking = agree(driver, publish(driver));

        rate(passenger, booking, 5)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("BOOKING_NOT_COMPLETED"));
        complete(booking);
        rate(api.loginNewUser(), booking, 5).andExpect(status().isNotFound());
    }

    @Test
    void rejectsScoreOutOfRangeAndLongComment() throws Exception {
        String booking = completedRide(driver);

        rate(passenger, booking, 0).andExpect(status().isBadRequest());
        rate(passenger, booking, 6).andExpect(status().isBadRequest());
        rate(passenger, booking, "{\"comment\":\"yaxshi\"}").andExpect(status().isBadRequest());
        rate(passenger, booking, "{\"score\":5,\"comment\":\"%s\"}".formatted("a".repeat(501)))
                .andExpect(status().isBadRequest());
    }

    @Test
    void tellsWhichRidesTheUserHasRated() throws Exception {
        String rated = completedRide(driver);
        String waiting = completedRide(driver);
        rate(passenger, rated, 3);

        api.get(passenger, "/api/v1/ratings/given?bookingIds=" + rated + "," + waiting)
                .andExpect(jsonPath("$.items[*].bookingId", contains(rated)))
                .andExpect(jsonPath("$.items[0].score").value(3));
    }

    @Test
    void simultaneousRatingsAreCountedOnce() throws Exception {
        String booking = completedRide(driver);
        Callable<Integer> attempt =
                () -> rate(passenger, booking, 5).andReturn().getResponse().getStatus();

        try (var pool = Executors.newFixedThreadPool(4)) {
            List<Integer> statuses =
                    pool.invokeAll(List.of(attempt, attempt, attempt, attempt)).stream()
                            .map(result -> result.resultNow())
                            .toList();
            assertThat(statuses).containsOnlyOnce(204).contains(409);
        }
    }

    @Test
    void betterRatedDriverIsShownFirstAndNobodyIsHidden() throws Exception {
        Session praised = api.loginApprovedDriver();
        rate(passenger, completedRide(driver), 1);
        rate(passenger, completedRide(praised), 5);
        String low = publish(driver);
        String high = publish(praised);

        api.get(passenger, "/api/v1/ride-requests/" + request() + "/matches")
                .andExpect(jsonPath("$.items[*].tripId", contains(high, low)))
                .andExpect(jsonPath("$.items[0].driverRating.average").value(5.0))
                .andExpect(jsonPath("$.items[1].driverRating.average").value(1.0));
    }

    @Test
    void driverSeesPassengerRating() throws Exception {
        rate(driver, completedRide(driver), 4);
        String trip = publish(driver);
        request();

        api.get(driver, "/api/v1/trips/" + trip + "/matches")
                .andExpect(jsonPath("$.items[0].passengerRating.average").value(4.0))
                .andExpect(jsonPath("$.items[0].passengerRating.count").value(1));
    }

    private ResultActions rate(Session author, String booking, int score) throws Exception {
        return rate(author, booking, "{\"score\":%d,\"comment\":\" \"}".formatted(score));
    }

    private ResultActions rate(Session author, String booking, String body) throws Exception {
        return api.post(author, "/api/v1/bookings/" + booking + "/rating", body);
    }

    private String completedRide(Session rideDriver) throws Exception {
        String trip = publish(rideDriver);
        String booking = agree(rideDriver, trip);
        complete(booking);
        api.post(rideDriver, "/api/v1/trips/" + trip + "/cancel", "");
        return booking;
    }

    /** Safar yurishi LiveTripApiTest'da tekshirilgan, bu yerda faqat natijasi kerak. */
    private void complete(String booking) {
        jdbc.sql("update bookings set status = 'COMPLETED' where id = :id")
                .param("id", UUID.fromString(booking))
                .update();
    }

    private String agree(Session rideDriver, String trip) throws Exception {
        String body =
                "{\"tripId\":\"%s\",\"rideRequestId\":\"%s\",\"pricePerPerson\":15000}"
                        .formatted(trip, request());
        String offer = ApiClient.idOf(api.post(passenger, "/api/v1/offers", body));
        String accepted =
                api.post(rideDriver, "/api/v1/offers/" + offer + "/accept", "")
                        .andExpect(status().isOk())
                        .andReturn()
                        .getResponse()
                        .getContentAsString();
        return JsonPath.read(accepted, "$.bookingId");
    }

    private String publish(Session owner) throws Exception {
        String body =
                """
                {"start":{"lat":41.30,"lon":69.20},"end":{"lat":41.30,"lon":69.30},
                 "departAt":"%s","seats":3,"radiusKm":1,"pricePerPerson":15000}
                """
                        .formatted(Instant.now().plus(Duration.ofMinutes(5)));
        return ApiClient.idOf(
                api.post(owner, "/api/v1/trips", body).andExpect(status().isCreated()));
    }

    private String request() throws Exception {
        String body =
                """
                {"pickup":{"lat":41.30,"lon":69.25},"dropoff":{"lat":41.30,"lon":69.28},
                 "departAt":"%s","partySize":1,"pricePerPerson":15000}
                """
                        .formatted(Instant.now().plus(Duration.ofMinutes(12)));
        return ApiClient.idOf(
                api.post(passenger, "/api/v1/ride-requests", body).andExpect(status().isCreated()));
    }
}
