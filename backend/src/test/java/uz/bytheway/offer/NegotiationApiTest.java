package uz.bytheway.offer;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.time.Duration;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.CyclicBarrier;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;

/** Safar 41.30 kenglik bo'ylab 69.20 dan 69.30 gacha boradi. */
@IntegrationTest
class NegotiationApiTest {

    @Autowired ApiClient api;
    @Autowired JdbcClient jdbc;

    private Session driver;
    private Session passenger;
    private Instant departure;

    @BeforeEach
    void prepare() throws Exception {
        jdbc.sql("update trips set status = 'CANCELLED'").update();
        jdbc.sql("update ride_requests set status = 'CANCELLED' where status = 'OPEN'").update();
        driver = api.loginApprovedDriver();
        passenger = api.loginNewUser();
        departure = Instant.now().plus(Duration.ofHours(5)).truncatedTo(ChronoUnit.SECONDS);
    }

    @Test
    void sidesAgreeStartingFromDifferentPrices() throws Exception {
        String trip = publish(driver, 3);
        String request = request(passenger, 69.22, 69.27, 1);

        String first = propose(driver, trip, request, 15_000);
        String second = ApiClient.idOf(counter(passenger, first, 11_000));
        String third = ApiClient.idOf(counter(driver, second, 13_000));
        String booking = bookingOf(accept(passenger, third).andExpect(status().isOk()));

        api.get(passenger, "/api/v1/bookings")
                .andExpect(jsonPath("$.items[*].id", contains(booking)))
                .andExpect(jsonPath("$.items[0].pricePerPerson").value(13_000))
                .andExpect(jsonPath("$.items[0].iAmDriver").value(false))
                .andExpect(jsonPath("$.items[0].counterpartPhone").value("+998901112233"))
                .andExpect(jsonPath("$.items[0].vehicle.plate").value("01A123BC"));
        api.get(driver, "/api/v1/bookings")
                .andExpect(jsonPath("$.items[0].counterpartPhone").value("+998901112233"))
                .andExpect(jsonPath("$.items[0].iAmDriver").value(true));
        assertThat(statusOf("ride_requests", request)).isEqualTo("MATCHED");
        assertThat(statusOf("offers", first)).isEqualTo("COUNTERED");
    }

    @Test
    void offerListHidesPhoneBeforeAgreement() throws Exception {
        propose(driver, publish(driver, 3), request(passenger, 69.22, 69.27, 1), 15_000);

        api.get(passenger, "/api/v1/offers")
                .andExpect(jsonPath("$.items[0].status").value("PENDING"))
                .andExpect(jsonPath("$.items[0].proposedByMe").value(false))
                .andExpect(jsonPath("$.items[0].pricePerPerson").value(15_000))
                .andExpect(jsonPath("$.items[0].counterpartPhone").doesNotExist())
                .andExpect(jsonPath("$.items[0].phone").doesNotExist());
        api.get(passenger, "/api/v1/bookings").andExpect(jsonPath("$.items", empty()));
    }

    @Test
    void proposerCannotAcceptOwnOffer() throws Exception {
        String offer =
                propose(passenger, publish(driver, 3), request(passenger, 69.22, 69.27, 1), 9_000);

        assertCode(
                accept(passenger, offer).andExpect(status().isForbidden()), "OFFER_NOT_YOUR_TURN");
        accept(driver, offer).andExpect(status().isOk());
    }

    @Test
    void strangerCannotProposeOrAnswer() throws Exception {
        String trip = publish(driver, 3);
        String request = request(passenger, 69.22, 69.27, 1);
        Session stranger = api.loginNewUser();

        assertCode(tryPropose(stranger, trip, request, 1), "OFFER_NOT_ALLOWED");
        String offer = propose(driver, trip, request, 15_000);
        accept(stranger, offer).andExpect(status().isNotFound());
        api.post(stranger, "/api/v1/offers/" + offer + "/reject", "")
                .andExpect(status().isNotFound());
    }

    @Test
    void allowsOneOpenOfferForThePair() throws Exception {
        String trip = publish(driver, 3);
        String request = request(passenger, 69.22, 69.27, 1);
        String offer = propose(driver, trip, request, 15_000);

        assertCode(tryPropose(passenger, trip, request, 9_000), "OFFER_ALREADY_PENDING");
        api.post(driver, "/api/v1/offers/" + offer + "/cancel", "")
                .andExpect(status().isNoContent());
        propose(passenger, trip, request, 9_000);
    }

    @Test
    void rejectsExpiredOfferAndAllowsNewOne() throws Exception {
        String trip = publish(driver, 3);
        String request = request(passenger, 69.22, 69.27, 1);
        String offer = propose(driver, trip, request, 15_000);
        jdbc.sql("update offers set expires_at = now() - interval '1 second' where id = :id")
                .param("id", UUID.fromString(offer))
                .update();

        assertCode(accept(passenger, offer).andExpect(status().isConflict()), "OFFER_EXPIRED");
        propose(driver, trip, request, 14_000);
        assertThat(statusOf("offers", offer)).isEqualTo("EXPIRED");
    }

    @Test
    void rejectsPairWithOppositeDirection() throws Exception {
        String request = request(passenger, 69.27, 69.22, 1);

        assertCode(tryPropose(driver, publish(driver, 3), request, 15_000), "ROUTE_MISMATCH");
    }

    @Test
    void agreementClosesOtherOffersOfThePassenger() throws Exception {
        String request = request(passenger, 69.22, 69.27, 1);
        String chosen = propose(driver, publish(driver, 3), request, 15_000);
        Session rival = api.loginApprovedDriver();
        String other = propose(rival, publish(rival, 3), request, 12_000);

        accept(passenger, chosen).andExpect(status().isOk());

        assertThat(statusOf("offers", other)).isEqualTo("CANCELLED");
    }

    @Test
    void fullCarClosesOnlyOffersOnTheSameSegment() throws Exception {
        String trip = publish(driver, 1);
        Session sameSegment = api.loginNewUser();
        Session nextSegment = api.loginNewUser();
        String chosen = propose(driver, trip, request(passenger, 69.21, 69.25, 1), 15_000);
        String overlapping = propose(driver, trip, request(sameSegment, 69.24, 69.28, 1), 15_000);
        String later = propose(driver, trip, request(nextSegment, 69.25, 69.29, 1), 15_000);

        accept(passenger, chosen).andExpect(status().isOk());

        assertThat(statusOf("offers", overlapping)).isEqualTo("CANCELLED");
        accept(nextSegment, later).andExpect(status().isOk());
    }

    @Test
    void fullCarClosesOffersSentByEitherSide() throws Exception {
        String trip = publish(driver, 1);
        Session invited = api.loginNewUser();
        Session asking = api.loginNewUser();
        String fromPassenger = propose(passenger, trip, request(passenger, 69.22, 69.27, 1), 9_000);
        String toOther = propose(driver, trip, request(invited, 69.22, 69.27, 1), 15_000);
        String fromOther = propose(asking, trip, request(asking, 69.22, 69.27, 1), 9_000);

        accept(driver, fromPassenger).andExpect(status().isOk());

        assertThat(statusOf("offers", toOther)).isEqualTo("CANCELLED");
        assertThat(statusOf("offers", fromOther)).isEqualTo("CANCELLED");
    }

    @Test
    void listsOffersOfOneRequestOnlyToItsOwner() throws Exception {
        String trip = publish(driver, 3);
        String request = request(passenger, 69.22, 69.27, 1);
        String offer = propose(driver, trip, request, 15_000);
        propose(driver, trip, request(passenger, 69.21, 69.26, 1), 15_000);
        String list = "/api/v1/offers?rideRequestId=" + request;

        api.get(passenger, list).andExpect(jsonPath("$.items[*].id", contains(offer)));
        api.get(api.loginNewUser(), list).andExpect(jsonPath("$.items", empty()));
    }

    @Test
    void listsOffersOfOneTripOnlyToItsDriver() throws Exception {
        String request = request(passenger, 69.22, 69.27, 1);
        Session otherDriver = api.loginApprovedDriver();
        String trip = publish(driver, 3);
        String offer = propose(passenger, trip, request, 9_000);
        propose(passenger, publish(otherDriver, 3), request, 9_000);
        String list = "/api/v1/offers?tripId=" + trip;

        api.get(driver, list).andExpect(jsonPath("$.items[*].id", contains(offer)));
        api.get(otherDriver, list).andExpect(jsonPath("$.items", empty()));
        api.get(passenger, list).andExpect(jsonPath("$.items", empty()));
    }

    @Test
    void agreementClosesRequestsThePassengerSentToOtherDrivers() throws Exception {
        String chosenTrip = publish(driver, 3);
        Session otherDriver = api.loginApprovedDriver();
        String otherTrip = publish(otherDriver, 3);
        String request = request(passenger, 69.22, 69.27, 1);
        String otherRequest = request(passenger, 69.21, 69.26, 1);
        String chosen = propose(passenger, chosenTrip, request, 9_000);
        String sameListing = propose(passenger, otherTrip, request, 9_000);
        String otherListing = propose(passenger, otherTrip, otherRequest, 9_000);
        String invitation = propose(driver, chosenTrip, otherRequest, 15_000);
        Session other = api.loginNewUser();
        String stranger = propose(other, otherTrip, request(other, 69.22, 69.27, 1), 9_000);

        accept(driver, chosen).andExpect(status().isOk());

        assertThat(statusOf("offers", sameListing)).isEqualTo("CANCELLED");
        assertThat(statusOf("offers", otherListing)).isEqualTo("CANCELLED");
        assertThat(statusOf("offers", invitation)).isEqualTo("PENDING");
        assertThat(statusOf("offers", stranger)).isEqualTo("PENDING");
        assertCode(accept(otherDriver, otherListing), "OFFER_CLOSED");
    }

    @Test
    void showsWhereDriverIsWhileOfferIsOpen() throws Exception {
        String trip = publish(driver, 3);
        String offer = propose(driver, trip, request(passenger, 69.22, 69.27, 1), 15_000);
        String place = "/api/v1/offers/" + offer + "/driver-place";

        api.get(passenger, place)
                .andExpect(jsonPath("$.onTheWay").value(false))
                .andExpect(jsonPath("$.location.lon").value(69.20))
                .andExpect(jsonPath("$.updatedAt").isEmpty());
        api.post(driver, "/api/v1/trips/" + trip + "/start", "").andExpect(status().isOk());
        api.post(driver, "/api/v1/trips/" + trip + "/location", "{\"lat\":41.31,\"lon\":69.202}")
                .andExpect(status().isNoContent());
        api.get(passenger, place)
                .andExpect(jsonPath("$.onTheWay").value(true))
                .andExpect(jsonPath("$.location.lat").value(41.31))
                .andExpect(jsonPath("$.location.lon").value(69.202))
                .andExpect(jsonPath("$.updatedAt").isNotEmpty());

        api.get(driver, place).andExpect(status().isNotFound());
        api.get(api.loginNewUser(), place).andExpect(status().isNotFound());
        api.post(passenger, "/api/v1/offers/" + offer + "/reject", "")
                .andExpect(status().isNoContent());
        assertCode(api.get(passenger, place), "OFFER_CLOSED");
    }

    @Test
    void searchHidesOccupiedSegment() throws Exception {
        String trip = publish(driver, 1);
        String chosen = propose(driver, trip, request(passenger, 69.21, 69.25, 1), 15_000);
        accept(passenger, chosen).andExpect(status().isOk());
        Session other = api.loginNewUser();
        String busy = request(other, 69.22, 69.27, 1);
        String free = request(other, 69.26, 69.29, 1);

        api.get(other, "/api/v1/ride-requests/" + busy + "/matches")
                .andExpect(jsonPath("$.items", empty()));
        api.get(other, "/api/v1/ride-requests/" + free + "/matches")
                .andExpect(jsonPath("$.items[*].tripId", contains(trip)))
                .andExpect(jsonPath("$.items[0].seats").value(1));
        api.get(driver, "/api/v1/trips/" + trip + "/matches")
                .andExpect(jsonPath("$.items[*].rideRequestId", contains(free)));
        assertCode(tryPropose(driver, trip, busy, 15_000), "NO_FREE_SEATS");
    }

    @Test
    void cancelledBookingFreesTheSeat() throws Exception {
        String trip = publish(driver, 1);
        String offer = propose(driver, trip, request(passenger, 69.22, 69.27, 1), 15_000);
        String booking = bookingOf(accept(passenger, offer));
        String cancel = "/api/v1/bookings/" + booking + "/cancel";

        api.post(api.loginNewUser(), cancel, "").andExpect(status().isNotFound());
        api.post(passenger, cancel, "").andExpect(status().isNoContent());
        api.get(passenger, "/api/v1/ride-requests")
                .andExpect(jsonPath("$.items[0].status").value("MATCHED"));
        assertCode(api.post(driver, cancel, ""), "BOOKING_CLOSED");

        api.get(driver, "/api/v1/bookings")
                .andExpect(jsonPath("$.items[0].status").value("CANCELLED"))
                .andExpect(jsonPath("$.items[0].counterpartPhone").isEmpty());
        propose(driver, trip, request(api.loginNewUser(), 69.22, 69.27, 1), 15_000);
    }

    @Test
    void passengerFindsAnotherDriverAfterDriverCancels() throws Exception {
        String trip = publish(driver, 1);
        String request = request(passenger, 69.22, 69.27, 1);
        String booking = bookingOf(accept(passenger, propose(driver, trip, request, 15_000)));

        api.post(driver, "/api/v1/bookings/" + booking + "/cancel", "")
                .andExpect(status().isNoContent());

        assertThat(statusOf("ride_requests", request)).isEqualTo("OPEN");
        Session other = api.loginApprovedDriver();
        String next = propose(other, publish(other, 1), request, 15_000);
        accept(passenger, next).andExpect(status().isOk());
        assertThat(statusOf("ride_requests", request)).isEqualTo("MATCHED");
    }

    @Test
    void cancelledTripClosesOffersAndBookings() throws Exception {
        String trip = publish(driver, 3);
        String agreed = request(passenger, 69.22, 69.27, 1);
        String booking = bookingOf(accept(passenger, propose(driver, trip, agreed, 1)));
        String open = propose(driver, trip, request(api.loginNewUser(), 69.22, 69.27, 1), 15_000);

        api.post(driver, "/api/v1/trips/" + trip + "/cancel", "").andExpect(status().isOk());

        assertThat(statusOf("offers", open)).isEqualTo("CANCELLED");
        assertThat(statusOf("bookings", booking)).isEqualTo("CANCELLED");
        assertThat(statusOf("ride_requests", agreed)).isEqualTo("OPEN");
    }

    @Test
    void cancelledRequestClosesOffers() throws Exception {
        String request = request(passenger, 69.22, 69.27, 1);
        String offer = propose(driver, publish(driver, 3), request, 15_000);

        api.post(passenger, "/api/v1/ride-requests/" + request + "/cancel", "");

        assertThat(statusOf("offers", offer)).isEqualTo("CANCELLED");
        assertCode(accept(passenger, offer), "RIDE_REQUEST_CLOSED");
    }

    @Test
    void movedRequestClosesOffersAndAllowsNewOne() throws Exception {
        String trip = publish(driver, 3);
        String request = request(passenger, 69.22, 69.27, 1);
        String offer = propose(driver, trip, request, 15_000);

        move(passenger, request, 69.22, 69.27).andExpect(status().isOk());
        assertThat(statusOf("offers", offer)).isEqualTo("PENDING");
        move(passenger, request, 69.23, 69.28).andExpect(status().isOk());

        assertThat(statusOf("offers", offer)).isEqualTo("CANCELLED");
        accept(passenger, offer).andExpect(status().isConflict());
        accept(passenger, propose(driver, trip, request, 14_000)).andExpect(status().isOk());
        api.get(driver, "/api/v1/bookings")
                .andExpect(jsonPath("$.items[0].pickup.lon").value(69.23));
        assertCode(move(passenger, request, 69.22, 69.27), "RIDE_REQUEST_CLOSED");
    }

    @Test
    void requestIsEitherAgreedOrMoved() throws Exception {
        for (int round = 0; round < 5; round++) {
            Session rival = api.loginNewUser();
            String request = request(rival, 69.22, 69.27, 1);
            String offer = propose(rival, publish(driver, 3), request, 9_000);

            List<Integer> statuses =
                    together(
                            List.of(
                                    () -> statusCode(accept(driver, offer)),
                                    () -> statusCode(move(rival, request, 69.23, 69.28))));

            assertThat(statuses).containsExactlyInAnyOrder(200, 409);
        }
    }

    @Test
    void lastSeatGoesToOnlyOnePassenger() throws Exception {
        String trip = publish(driver, 1);
        List<Callable<Integer>> attempts = new ArrayList<>();
        for (int i = 0; i < 6; i++) {
            Session rival = api.loginNewUser();
            String offer = propose(driver, trip, request(rival, 69.22, 69.27, 1), 15_000);
            attempts.add(() -> statusCode(accept(rival, offer)));
        }

        assertThat(together(attempts)).containsOnlyOnce(200).containsOnly(200, 409);
        assertThat(countBookings("trip_id", trip)).isEqualTo(1);
    }

    @Test
    void passengerAgreesWithOnlyOneDriver() throws Exception {
        String request = request(passenger, 69.22, 69.27, 1);
        List<Callable<Integer>> attempts = new ArrayList<>();
        for (int i = 0; i < 4; i++) {
            Session rival = api.loginApprovedDriver();
            String offer = propose(passenger, publish(rival, 3), request, 9_000);
            attempts.add(() -> statusCode(accept(rival, offer)));
        }

        assertThat(together(attempts)).containsOnlyOnce(200).containsOnly(200, 409);
        assertThat(countBookings("ride_request_id", request)).isEqualTo(1);
    }

    @Test
    void onlyOneOfPassengersRequestsFromDifferentListingsIsAccepted() throws Exception {
        List<Callable<Integer>> attempts = new ArrayList<>();
        for (int i = 0; i < 4; i++) {
            Session rival = api.loginApprovedDriver();
            String listing = request(passenger, 69.22, 69.27, 1);
            String offer = propose(passenger, publish(rival, 3), listing, 9_000);
            attempts.add(() -> statusCode(accept(rival, offer)));
        }

        assertThat(together(attempts)).containsOnlyOnce(200).containsOnly(200, 409);
    }

    @Test
    void repeatedAcceptReturnsTheSameBooking() throws Exception {
        String request = request(passenger, 69.22, 69.27, 1);
        String offer = propose(driver, publish(driver, 3), request, 15_000);
        Callable<String> attempt = () -> bookingOf(accept(passenger, offer));

        List<String> bookings = together(List.of(attempt, attempt, attempt, attempt));

        assertThat(bookings).containsOnly(bookings.getFirst());
        assertThat(countBookings("ride_request_id", request)).isEqualTo(1);
    }

    @Test
    void cancelledTripNeverKeepsActiveBooking() throws Exception {
        for (int round = 0; round < 5; round++) {
            String trip = publish(driver, 1);
            Session rival = api.loginNewUser();
            String offer = propose(driver, trip, request(rival, 69.22, 69.27, 1), 15_000);

            List<Integer> statuses =
                    together(
                            List.of(
                                    () -> statusCode(accept(rival, offer)),
                                    () ->
                                            statusCode(
                                                    api.post(
                                                            driver,
                                                            "/api/v1/trips/" + trip + "/cancel",
                                                            ""))));

            assertThat(statuses.get(0)).isIn(200, 409);
            assertThat(statuses.get(1)).isEqualTo(200);
            assertThat(
                            jdbc.sql(
                                            "select count(*) from bookings"
                                                    + " where trip_id = :id and status = 'ACCEPTED'")
                                    .param("id", UUID.fromString(trip))
                                    .query(Integer.class)
                                    .single())
                    .isZero();
        }
    }

    private static <T> List<T> together(List<Callable<T>> attempts) throws Exception {
        CyclicBarrier start = new CyclicBarrier(attempts.size());
        try (ExecutorService pool = Executors.newFixedThreadPool(attempts.size())) {
            List<Future<T>> running =
                    attempts.stream()
                            .map(attempt ->
                                    pool.submit(() -> {
                                        start.await();
                                        return attempt.call();
                                    }))
                            .toList();
            List<T> results = new ArrayList<>();
            for (Future<T> result : running) {
                results.add(result.get());
            }
            return results;
        }
    }

    private String publish(Session owner, int seats) throws Exception {
        String body =
                """
                {"start":{"lat":41.30,"lon":69.20},"end":{"lat":41.30,"lon":69.30},
                 "departAt":"%s","seats":%d,"radiusKm":1,"pricePerPerson":15000}
                """
                        .formatted(departure, seats);
        return ApiClient.idOf(
                api.post(owner, "/api/v1/trips", body).andExpect(status().isCreated()));
    }

    private String request(Session owner, double fromLon, double toLon, int people)
            throws Exception {
        String body =
                """
                {"pickup":{"lat":41.30,"lon":%s},"dropoff":{"lat":41.30,"lon":%s},
                 "departAt":"%s","partySize":%d,"pricePerPerson":9000}
                """
                        .formatted(fromLon, toLon, departure.plus(Duration.ofMinutes(9)), people);
        return ApiClient.idOf(
                api.post(owner, "/api/v1/ride-requests", body).andExpect(status().isCreated()));
    }

    private ResultActions move(Session owner, String request, double fromLon, double toLon)
            throws Exception {
        String body =
                """
                {"pickup":{"lat":41.30,"lon":%s},"dropoff":{"lat":41.30,"lon":%s}}
                """
                        .formatted(fromLon, toLon);
        return api.put(owner, "/api/v1/ride-requests/" + request + "/route", body);
    }

    private String propose(Session owner, String trip, String request, long price)
            throws Exception {
        return ApiClient.idOf(
                tryPropose(owner, trip, request, price).andExpect(status().isCreated()));
    }

    private ResultActions tryPropose(Session owner, String trip, String request, long price)
            throws Exception {
        String body =
                """
                {"tripId":"%s","rideRequestId":"%s","pricePerPerson":%d}
                """
                        .formatted(trip, request, price);
        return api.post(owner, "/api/v1/offers", body);
    }

    private ResultActions counter(Session owner, String offer, long price) throws Exception {
        return api.post(
                        owner,
                        "/api/v1/offers/" + offer + "/counter",
                        "{\"pricePerPerson\":%d}".formatted(price))
                .andExpect(status().isCreated());
    }

    private ResultActions accept(Session owner, String offer) throws Exception {
        return api.post(owner, "/api/v1/offers/" + offer + "/accept", "");
    }

    private static String bookingOf(ResultActions accepted) throws Exception {
        return JsonPath.read(
                accepted.andReturn().getResponse().getContentAsString(), "$.bookingId");
    }

    private static int statusCode(ResultActions result) {
        return result.andReturn().getResponse().getStatus();
    }

    private static void assertCode(ResultActions result, String code) throws Exception {
        result.andExpect(jsonPath("$.code").value(code));
    }

    private String statusOf(String table, String id) {
        return jdbc.sql("select status from " + table + " where id = :id")
                .param("id", UUID.fromString(id))
                .query(String.class)
                .single();
    }

    private int countBookings(String column, String id) {
        return jdbc.sql("select count(*) from bookings where " + column + " = :id")
                .param("id", UUID.fromString(id))
                .query(Integer.class)
                .single();
    }
}
