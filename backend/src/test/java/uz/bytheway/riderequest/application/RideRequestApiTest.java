package uz.bytheway.riderequest.application;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.context.event.ApplicationEvents;
import org.springframework.test.context.event.RecordApplicationEvents;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;
import uz.bytheway.RideScenario;
import uz.bytheway.riderequest.RideRequestExpiring;

@IntegrationTest
@RecordApplicationEvents
class RideRequestApiTest {

    private static final String REQUESTS = "/api/v1/ride-requests";
    private static final String SAVED_REQUESTS = "/api/v1/saved-requests";

    @Autowired ApiClient api;
    @Autowired RideScenario rides;
    @Autowired JdbcClient jdbc;
    @Autowired RideRequestExpiry expiry;

    private Session passenger;

    @BeforeEach
    void login() throws Exception {
        passenger = api.loginNewUser();
    }

    @Test
    void passengerOpensAndCancelsRequest() throws Exception {
        String id =
                ApiClient.idOf(
                        api.post(passenger, REQUESTS, request("69.25", inOneHour()))
                                .andExpect(status().isCreated())
                                .andExpect(jsonPath("$.status").value("OPEN"))
                                .andExpect(jsonPath("$.pricePerPerson").value(10000)));

        api.post(api.loginNewUser(), REQUESTS + "/" + id + "/cancel", "")
                .andExpect(status().isNotFound());
        api.post(passenger, REQUESTS + "/" + id + "/cancel", "").andExpect(status().isOk());

        api.get(passenger, REQUESTS).andExpect(jsonPath("$.items[0].status").value("CANCELLED"));
        api.post(passenger, REQUESTS + "/" + id + "/cancel", "")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("RIDE_REQUEST_CLOSED"));
    }

    @Test
    void onlyOwnerMovesOpenRequest() throws Exception {
        String id = ApiClient.idOf(api.post(passenger, REQUESTS, request("69.25", inOneHour())));
        String route = REQUESTS + "/" + id + "/route";

        api.put(api.loginNewUser(), route, route("69.21", "69.28"))
                .andExpect(status().isNotFound());
        api.put(passenger, route, route("69.21", "69.21"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("SAME_POINTS"));
        api.put(passenger, route, route("69.21", "69.28")).andExpect(status().isOk());

        api.get(passenger, REQUESTS)
                .andExpect(jsonPath("$.items[0].pickup.lon").value(69.21))
                .andExpect(jsonPath("$.items[0].dropoff.lon").value(69.28));
        api.post(passenger, REQUESTS + "/" + id + "/cancel", "");
        api.put(passenger, route, route("69.22", "69.28"))
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("RIDE_REQUEST_CLOSED"));
    }

    @Test
    void onlyOwnerExtendsRequest() throws Exception {
        String id = ApiClient.idOf(api.post(passenger, REQUESTS, request("69.25", inOneHour())));
        String extend = REQUESTS + "/" + id + "/extend";
        endWindow(id, Duration.ofMinutes(-10));
        api.get(passenger, REQUESTS).andExpect(jsonPath("$.items[0].status").value("EXPIRED"));

        api.post(api.loginNewUser(), extend, "{\"minutes\":15}").andExpect(status().isNotFound());
        api.post(passenger, extend, "{\"minutes\":0}").andExpect(status().isBadRequest());
        api.post(passenger, extend, "{\"minutes\":15}")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("OPEN"));
    }

    @Test
    void remindsOnceThenHidesAndCancelsWithoutAnswer(ApplicationEvents events) throws Exception {
        String id = ApiClient.idOf(api.post(passenger, REQUESTS, request("69.25", inOneHour())));
        expiry.advance();
        assertThat(remindersOf(id, events)).isZero();

        endWindow(id, Duration.ofMinutes(4));
        expiry.advance();
        expiry.advance();
        assertThat(remindersOf(id, events)).isEqualTo(1);
        assertThat(rides.statusOf("ride_requests", id)).isEqualTo("OPEN");

        endWindow(id, Duration.ofMinutes(-29));
        expiry.advance();
        assertThat(rides.statusOf("ride_requests", id)).isEqualTo("EXPIRED");

        endWindow(id, Duration.ofMinutes(-31));
        expiry.advance();
        assertThat(rides.statusOf("ride_requests", id)).isEqualTo("CANCELLED");
    }

    @Test
    void rejectsSamePickupAndDropoff() throws Exception {
        api.post(passenger, REQUESTS, request("69.20", inOneHour()))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("SAME_POINTS"));
    }

    @Test
    void rejectsCoordinatesOutsideTheMap() throws Exception {
        api.post(passenger, REQUESTS, request("200", inOneHour()))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("VALIDATION_FAILED"));
    }

    @Test
    void savedRequestBelongsOnlyToItsOwner() throws Exception {
        String body =
                """
                {"name":" Ishga ","pickup":{"lat":41.3,"lon":69.2},"dropoff":{"lat":41.3,"lon":69.3},
                 "partySize":2,"pricePerPerson":9000}
                """;
        String id =
                ApiClient.idOf(
                        api.post(passenger, SAVED_REQUESTS, body).andExpect(status().isCreated()));
        Session stranger = api.loginNewUser();

        api.get(passenger, SAVED_REQUESTS)
                .andExpect(jsonPath("$.items[0].name").value("Ishga"))
                .andExpect(jsonPath("$.items[0].dropoff.lon").value(69.3))
                .andExpect(jsonPath("$.items[0].partySize").value(2))
                .andExpect(jsonPath("$.items[0].pricePerPerson").value(9000));
        api.get(stranger, SAVED_REQUESTS).andExpect(jsonPath("$.total").value(0));

        api.delete(stranger, SAVED_REQUESTS + "/" + id)
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("SAVED_REQUEST_NOT_FOUND"));
        api.delete(passenger, SAVED_REQUESTS + "/" + id).andExpect(status().isNoContent());
        api.get(passenger, SAVED_REQUESTS).andExpect(jsonPath("$.total").value(0));
    }

    private void endWindow(String id, Duration fromNow) {
        Timestamp end = Timestamp.from(Instant.now().plus(fromNow));
        jdbc.sql(
                        """
                        update ride_requests
                        set departs_at = :end, window_start = :end, window_end = :end
                        where id = :id
                        """)
                .param("end", end)
                .param("id", UUID.fromString(id))
                .update();
    }

    private static long remindersOf(String id, ApplicationEvents events) {
        return events.stream(RideRequestExpiring.class)
                .filter(event -> event.requestId().toString().equals(id))
                .count();
    }

    private static Instant inOneHour() {
        return Instant.now().plus(Duration.ofHours(1));
    }

    private static String route(String pickupLon, String dropoffLon) {
        return """
        {"pickup":{"lat":41.30,"lon":%s},"dropoff":{"lat":41.30,"lon":%s}}
        """
                .formatted(pickupLon, dropoffLon);
    }

    private static String request(String dropoffLon, Instant departAt) {
        return """
        {"pickup":{"lat":41.30,"lon":69.20},"dropoff":{"lat":41.30,"lon":%s},
         "departAt":"%s","partySize":1,"pricePerPerson":10000}
        """
                .formatted(dropoffLon, departAt);
    }
}
