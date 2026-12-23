package uz.bytheway;

import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import uz.bytheway.ApiClient.Session;

/** Bir-biriga mos safar va e'lon, ular asosidagi kelishuv. */
@Component
public class RideScenario {

    private final ApiClient api;
    private final JdbcClient jdbc;

    RideScenario(ApiClient api, JdbcClient jdbc) {
        this.api = api;
        this.jdbc = jdbc;
    }

    /** Boshqa testlarning e'lonlari qidiruv natijasiga aralashmasligi uchun. */
    public void closeEverything() {
        jdbc.sql("delete from trip_positions").update();
        jdbc.sql("update trips set status = 'CANCELLED'").update();
        jdbc.sql("update ride_requests set status = 'CANCELLED' where status = 'OPEN'").update();
    }

    public String publish(Session driver) throws Exception {
        String body =
                """
                {"start":{"lat":41.30,"lon":69.20},"end":{"lat":41.30,"lon":69.30},
                 "departAt":"%s","seats":3,"radiusKm":1,"pricePerPerson":15000}
                """
                        .formatted(Instant.now().plus(Duration.ofMinutes(5)));
        return ApiClient.idOf(
                api.post(driver, "/api/v1/trips", body).andExpect(status().isCreated()));
    }

    public String request(Session passenger) throws Exception {
        String body =
                """
                {"pickup":{"lat":41.30,"lon":69.25},"dropoff":{"lat":41.30,"lon":69.28},
                 "departAt":"%s","partySize":1,"pricePerPerson":15000}
                """
                        .formatted(Instant.now().plus(Duration.ofMinutes(12)));
        return ApiClient.idOf(
                api.post(passenger, "/api/v1/ride-requests", body).andExpect(status().isCreated()));
    }

    public String agree(Session driver, String trip, Session passenger) throws Exception {
        String body =
                "{\"tripId\":\"%s\",\"rideRequestId\":\"%s\",\"pricePerPerson\":15000}"
                        .formatted(trip, request(passenger));
        String offer = ApiClient.idOf(api.post(passenger, "/api/v1/offers", body));
        String accepted =
                api.post(driver, "/api/v1/offers/" + offer + "/accept", "")
                        .andExpect(status().isOk())
                        .andReturn()
                        .getResponse()
                        .getContentAsString();
        return JsonPath.read(accepted, "$.bookingId");
    }

    public String statusOf(String table, String id) {
        return jdbc.sql("select status from " + table + " where id = :id")
                .param("id", UUID.fromString(id))
                .query(String.class)
                .single();
    }
}
