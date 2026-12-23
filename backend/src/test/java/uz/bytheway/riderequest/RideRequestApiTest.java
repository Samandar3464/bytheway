package uz.bytheway.riderequest;

import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import java.time.Instant;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;

@IntegrationTest
class RideRequestApiTest {

    private static final String REQUESTS = "/api/v1/ride-requests";

    @Autowired ApiClient api;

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

    private static Instant inOneHour() {
        return Instant.now().plus(Duration.ofHours(1));
    }

    private static String request(String dropoffLon, Instant departAt) {
        return """
        {"pickup":{"lat":41.30,"lon":69.20},"dropoff":{"lat":41.30,"lon":%s},
         "departAt":"%s","partySize":1,"pricePerPerson":10000}
        """
                .formatted(dropoffLon, departAt);
    }
}
