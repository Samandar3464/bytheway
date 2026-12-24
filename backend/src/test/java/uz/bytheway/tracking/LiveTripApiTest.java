package uz.bytheway.tracking;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.allOf;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.hamcrest.Matchers.greaterThan;
import static org.hamcrest.Matchers.lessThan;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;

/**
 * Safar 69.20 dan 69.30 gacha, 11,1 km. Sof vaqti 20 daqiqa, koeffitsiyent bilan 24 dan 34
 * daqiqagacha.
 */
@IntegrationTest
class LiveTripApiTest {

    @Autowired ApiClient api;
    @Autowired JdbcClient jdbc;

    private Session driver;
    private Session passenger;

    @BeforeEach
    void prepare() throws Exception {
        jdbc.sql("delete from trip_positions").update();
        jdbc.sql("update trips set status = 'CANCELLED'").update();
        jdbc.sql("update ride_requests set status = 'CANCELLED' where status = 'OPEN'").update();
        driver = api.loginApprovedDriver();
        passenger = api.loginNewUser();
    }

    @Test
    void rideGoesFromStartToCompletion() throws Exception {
        String trip = publish();
        String booking = agree(trip, passenger, 69.25, 69.28);

        assertCode(mark(booking, "pickup"), "TRIP_NOT_STARTED");
        act(trip, "start")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("ACTIVE"));
        assertCode(mark(booking, "dropoff"), "BOOKING_STATUS_CHANGED");
        mark(booking, "pickup").andExpect(status().isNoContent());
        assertCode(act(trip, "complete"), "PASSENGERS_LEFT");
        assertCode(act(trip, "cancel"), "PASSENGER_ON_BOARD");
        mark(booking, "dropoff").andExpect(status().isNoContent());
        act(trip, "complete")
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.status").value("COMPLETED"));

        assertThat(statusOf("bookings", booking)).isEqualTo("COMPLETED");
        assertThat(positionRows(trip)).isZero();
    }

    @Test
    void onlyDriverMarksPassengers() throws Exception {
        String trip = publish();
        String booking = agree(trip, passenger, 69.25, 69.28);
        act(trip, "start");

        api.post(passenger, "/api/v1/bookings/" + booking + "/pickup", "")
                .andExpect(status().isNotFound());
        api.post(passenger, "/api/v1/trips/" + trip + "/start", "")
                .andExpect(status().isNotFound());
    }

    @Test
    void noShowNeedsWaiting() throws Exception {
        String trip = publish();
        String booking = agree(trip, passenger, 69.25, 69.28);
        act(trip, "start");

        assertCode(mark(booking, "no-show"), "NO_SHOW_TOO_EARLY");
        jdbc.sql("update bookings set pickup_at = now() - interval '4 minutes' where id = :id")
                .param("id", UUID.fromString(booking))
                .update();
        mark(booking, "no-show").andExpect(status().isNoContent());
        act(trip, "complete").andExpect(status().isOk());
    }

    @Test
    void driverHasOneActiveTrip() throws Exception {
        act(publish(), "start");
        String second = publish();

        assertCode(act(second, "start"), "ANOTHER_TRIP_ACTIVE");
    }

    @Test
    void passengerSeesDriverApproaching() throws Exception {
        String trip = publish();
        String booking = agree(trip, passenger, 69.25, 69.28);
        String approach = "/api/v1/bookings/" + booking + "/approach";

        api.get(passenger, approach)
                .andExpect(jsonPath("$.state").value("NOT_STARTED"))
                .andExpect(jsonPath("$.location").isEmpty());
        act(trip, "start");
        elapse(trip);
        report(trip, 69.23).andExpect(status().isNoContent());

        api.get(passenger, approach)
                .andExpect(jsonPath("$.state").value("ON_THE_WAY"))
                .andExpect(jsonPath("$.distanceMeters", allOf(greaterThan(2_100), lessThan(2_300))))
                .andExpect(jsonPath("$.minutes", allOf(greaterThan(3), lessThan(8))))
                .andExpect(jsonPath("$.location.lat").value(41.301))
                .andExpect(jsonPath("$.location.lon").value(69.23));
        elapse(trip);
        report(trip, 69.251);
        api.get(passenger, approach).andExpect(jsonPath("$.state").value("ARRIVED"));
        api.get(driver, approach).andExpect(status().isNotFound());
        api.get(api.loginNewUser(), approach).andExpect(status().isNotFound());
    }

    @Test
    void passengerSeesCarThatLeftTheRoute() throws Exception {
        String trip = publish();
        String booking = agree(trip, passenger, 69.25, 69.28);
        act(trip, "start");
        for (String detour : new String[] {"41.32", "41.33"}) {
            api.post(
                            driver,
                            "/api/v1/trips/" + trip + "/location",
                            "{\"lat\":%s,\"lon\":69.21}".formatted(detour))
                    .andExpect(status().isNoContent());
        }

        api.get(passenger, "/api/v1/bookings/" + booking + "/approach")
                .andExpect(jsonPath("$.state").value("ON_THE_WAY"))
                .andExpect(jsonPath("$.location.lat").value(41.33))
                .andExpect(jsonPath("$.location.lon").value(69.21));
        assertThat(positionRows(trip)).isEqualTo(1);
    }

    @Test
    void driverWhoDroveAwayHasNotArrived() throws Exception {
        String trip = publish();
        String booking = agree(trip, passenger, 69.25, 69.28);
        String approach = "/api/v1/bookings/" + booking + "/approach";
        act(trip, "start");
        elapse(trip);
        report(trip, 69.251);
        api.get(passenger, approach).andExpect(jsonPath("$.state").value("ARRIVED"));

        report(trip, 69.284);
        api.get(passenger, approach)
                .andExpect(jsonPath("$.state").value("ON_THE_WAY"))
                .andExpect(jsonPath("$.distanceMeters", allOf(greaterThan(2_800), lessThan(2_900))))
                .andExpect(jsonPath("$.minutes", greaterThan(3)));
    }

    @Test
    void acceptsLocationOnlyFromDriverOnTheWay() throws Exception {
        String trip = publish();

        assertCode(report(trip, 69.21), "TRIP_NOT_STARTED");
        act(trip, "start");
        api.post(passenger, "/api/v1/trips/" + trip + "/location", "{\"lat\":41.3,\"lon\":69.2}")
                .andExpect(status().isNotFound());
        api.post(driver, "/api/v1/trips/" + trip + "/location", "{\"lat\":141.3,\"lon\":69.2}")
                .andExpect(status().isBadRequest());
    }

    @Test
    void positionNeitherGoesBackNorJumps() throws Exception {
        String trip = publish();
        act(trip, "start");

        report(trip, 69.29);
        assertThat(position(trip)).isLessThan(0.1);
        elapse(trip);
        report(trip, 69.25);
        report(trip, 69.22);
        assertThat(position(trip)).isBetween(0.49, 0.51);
    }

    @Test
    void movingTripMatchesOnlyPassengersAhead() throws Exception {
        String trip = publish();
        act(trip, "start");
        elapse(trip);
        report(trip, 69.25);
        String behind = request(passenger, 69.22, 69.28);
        String ahead = request(passenger, 69.26, 69.29);

        api.get(driver, "/api/v1/trips/" + trip + "/matches")
                .andExpect(jsonPath("$.items[*].rideRequestId", contains(ahead)));
        api.get(passenger, "/api/v1/ride-requests/" + ahead + "/matches")
                .andExpect(jsonPath("$.items[*].tripId", contains(trip)));
        api.get(passenger, "/api/v1/ride-requests/" + behind + "/matches")
                .andExpect(jsonPath("$.items", empty()));
        assertCode(propose(trip, behind), "ROUTE_MISMATCH");
    }

    @Test
    void offerCannotBeAcceptedAfterDriverPassedThePickup() throws Exception {
        String trip = publish();
        act(trip, "start");
        String offer = ApiClient.idOf(propose(trip, request(passenger, 69.22, 69.28)));
        elapse(trip);
        report(trip, 69.25);

        assertCode(
                api.post(passenger, "/api/v1/offers/" + offer + "/accept", ""), "ROUTE_MISMATCH");
    }

    /** Haydovchi bir necha daqiqa yurgan: aks holda katta siljish ishonchsiz deb qisqartiriladi. */
    private void elapse(String trip) {
        jdbc.sql(
                        "update trip_positions set updated_at = updated_at - interval '5 minutes'"
                                + " where trip_id = :id")
                .param("id", UUID.fromString(trip))
                .update();
    }

    private double position(String trip) {
        return jdbc.sql("select route_position from trip_positions where trip_id = :id")
                .param("id", UUID.fromString(trip))
                .query(Double.class)
                .single();
    }

    private int positionRows(String trip) {
        return jdbc.sql("select count(*) from trip_positions where trip_id = :id")
                .param("id", UUID.fromString(trip))
                .query(Integer.class)
                .single();
    }

    private ResultActions act(String trip, String action) throws Exception {
        return api.post(driver, "/api/v1/trips/" + trip + "/" + action, "");
    }

    private ResultActions mark(String booking, String action) throws Exception {
        return api.post(driver, "/api/v1/bookings/" + booking + "/" + action, "");
    }

    private ResultActions report(String trip, double lon) throws Exception {
        return api.post(
                driver,
                "/api/v1/trips/" + trip + "/location",
                "{\"lat\":41.301,\"lon\":%s}".formatted(lon));
    }

    private String publish() throws Exception {
        String body =
                """
                {"start":{"lat":41.30,"lon":69.20},"end":{"lat":41.30,"lon":69.30},
                 "departAt":"%s","seats":3,"radiusKm":1,"pricePerPerson":15000}
                """
                        .formatted(Instant.now().plus(Duration.ofMinutes(1)));
        return ApiClient.idOf(
                api.post(driver, "/api/v1/trips", body).andExpect(status().isCreated()));
    }

    private String request(Session owner, double fromLon, double toLon) throws Exception {
        String body =
                """
                {"pickup":{"lat":41.30,"lon":%s},"dropoff":{"lat":41.30,"lon":%s},
                 "departAt":"%s","partySize":1,"pricePerPerson":9000}
                """
                        .formatted(fromLon, toLon, Instant.now().plus(Duration.ofMinutes(9)));
        return ApiClient.idOf(
                api.post(owner, "/api/v1/ride-requests", body).andExpect(status().isCreated()));
    }

    private ResultActions propose(String trip, String request) throws Exception {
        String body =
                """
                {"tripId":"%s","rideRequestId":"%s","pricePerPerson":15000}
                """
                        .formatted(trip, request);
        return api.post(driver, "/api/v1/offers", body);
    }

    private String agree(String trip, Session owner, double fromLon, double toLon)
            throws Exception {
        String offer = ApiClient.idOf(propose(trip, request(owner, fromLon, toLon)));
        String accepted =
                api.post(owner, "/api/v1/offers/" + offer + "/accept", "")
                        .andReturn()
                        .getResponse()
                        .getContentAsString();
        return JsonPath.read(accepted, "$.bookingId");
    }

    private String statusOf(String table, String id) {
        return jdbc.sql("select status from " + table + " where id = :id")
                .param("id", UUID.fromString(id))
                .query(String.class)
                .single();
    }

    private static void assertCode(ResultActions result, String code) throws Exception {
        result.andExpect(jsonPath("$.code").value(code));
    }
}
