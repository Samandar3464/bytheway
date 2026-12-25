package uz.bytheway.notification;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.awaitility.Awaitility.await;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.WebSocket;
import java.net.http.WebSocketHandshakeException;
import java.time.Duration;
import java.time.Instant;
import java.util.concurrent.BlockingQueue;
import java.util.concurrent.CompletionStage;
import java.util.concurrent.LinkedBlockingQueue;
import java.util.concurrent.TimeUnit;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;
import uz.bytheway.RideScenario;

/** WebSocket uchun haqiqiy port kerak, MockMvc uni ocholmaydi. */
@IntegrationTest
@SpringBootTest(webEnvironment = SpringBootTest.WebEnvironment.RANDOM_PORT)
class LiveSignalTest {

    @Autowired ApiClient api;
    @Autowired RideScenario rides;
    @Autowired JdbcClient jdbc;
    @LocalServerPort int port;

    private final HttpClient http = HttpClient.newHttpClient();
    private Session driver;
    private Session passenger;

    @BeforeEach
    void prepare() throws Exception {
        jdbc.sql("update ride_requests set status = 'CANCELLED' where status = 'OPEN'").update();
        driver = api.loginApprovedDriver();
        passenger = api.loginNewUser();
    }

    @AfterEach
    void disconnect() {
        http.shutdownNow();
    }

    @Test
    void refusesConnectionWithoutToken() {
        assertThatThrownBy(() -> connect("Bearer wrong"))
                .hasCauseInstanceOf(WebSocketHandshakeException.class)
                .satisfies(error -> {
                    var refused = (WebSocketHandshakeException) error.getCause();
                    assertThat(refused.getResponse().statusCode()).isEqualTo(401);
                });
    }

    @Test
    void tellsEachSideWhatChanged() throws Exception {
        String request = request();
        awaitDriversSearched();
        BlockingQueue<String> toPassenger = connect(passenger.authorization());
        BlockingQueue<String> toDriver = connect(driver.authorization());

        String trip = publish();
        assertThat(next(toPassenger)).isEqualTo("{\"type\":\"MATCH_FOUND\"}");

        String offer =
                ApiClient.idOf(
                        api.post(
                                driver,
                                "/api/v1/offers",
                                """
                                {"tripId":"%s","rideRequestId":"%s","pricePerPerson":15000}
                                """
                                        .formatted(trip, request)));
        assertThat(next(toPassenger)).isEqualTo("{\"type\":\"OFFER_RECEIVED\"}");

        api.post(passenger, "/api/v1/offers/" + offer + "/accept", "").andExpect(status().isOk());
        assertThat(next(toDriver)).isEqualTo("{\"type\":\"OFFER_ACCEPTED\"}");

        api.post(driver, "/api/v1/trips/" + trip + "/cancel", "").andExpect(status().isOk());
        assertThat(next(toPassenger)).isEqualTo("{\"type\":\"BOOKING_CANCELLED\"}");
        assertThat(toDriver).isEmpty();
    }

    @Test
    void tellsPassengerThatDriverDepartedAndDriverAboutNewPassenger() throws Exception {
        BlockingQueue<String> toDriver = connect(driver.authorization());
        String trip = publish();
        String request = request();
        assertThat(next(toDriver)).isEqualTo("{\"type\":\"PASSENGER_FOUND\"}");
        api.put(
                        passenger,
                        "/api/v1/ride-requests/" + request + "/route",
                        """
                        {"pickup":{"lat":41.30,"lon":69.23},"dropoff":{"lat":41.30,"lon":69.27}}
                        """)
                .andExpect(status().isOk());
        assertThat(next(toDriver)).isEqualTo("{\"type\":\"PASSENGER_FOUND\"}");

        String offer =
                ApiClient.idOf(
                        api.post(
                                driver,
                                "/api/v1/offers",
                                """
                                {"tripId":"%s","rideRequestId":"%s","pricePerPerson":15000}
                                """
                                        .formatted(trip, request)));
        api.post(passenger, "/api/v1/offers/" + offer + "/accept", "").andExpect(status().isOk());
        BlockingQueue<String> toPassenger = connect(passenger.authorization());
        api.post(driver, "/api/v1/trips/" + trip + "/start", "").andExpect(status().isOk());

        assertThat(next(toPassenger)).isEqualTo("{\"type\":\"DRIVER_DEPARTED\"}");
    }

    @Test
    void tellsApplicantAboutEachDecision() throws Exception {
        String application = api.applyAsDriver(passenger);
        BlockingQueue<String> toApplicant = connect(passenger.authorization());

        api.reviewDriver(application, "reject", "{\"reason\":\"Rasm xira\"}")
                .andExpect(status().isOk());
        assertThat(next(toApplicant)).isEqualTo("{\"type\":\"DRIVER_REVIEWED\"}");

        api.reviewDriver(api.applyAsDriver(passenger), "approve", "{}").andExpect(status().isOk());
        assertThat(next(toApplicant)).isEqualTo("{\"type\":\"DRIVER_REVIEWED\"}");
    }

    @Test
    void tellsBothSidesWhatAdministratorCancelled() throws Exception {
        Session admin = api.loginAdmin();
        String trip = rides.publish(driver);
        String booking = rides.agree(driver, trip, passenger);
        String open = rides.request(passenger);
        BlockingQueue<String> toDriver = connect(driver.authorization());
        BlockingQueue<String> toPassenger = connect(passenger.authorization());

        cancel(admin, "bookings/" + booking).andExpect(status().isNoContent());
        awaitSignal(toDriver, "BOOKING_CANCELLED");
        awaitSignal(toPassenger, "BOOKING_CANCELLED");

        cancel(admin, "trips/" + trip).andExpect(status().isOk());
        awaitSignal(toDriver, "TRIP_CANCELLED");

        cancel(admin, "ride-requests/" + open).andExpect(status().isOk());
        awaitSignal(toPassenger, "RIDE_REQUEST_CANCELLED");
    }

    @Test
    void tellsDriverThatPermissionWasRevoked() throws Exception {
        String application = api.applyAsDriver(passenger);
        api.reviewDriver(application, "approve", "{}").andExpect(status().isOk());
        BlockingQueue<String> toDriver = connect(passenger.authorization());

        api.reviewDriver(application, "revoke", "{\"reason\":\"Mashina sotilgan\"}")
                .andExpect(status().isOk());

        assertThat(next(toDriver)).isEqualTo("{\"type\":\"DRIVER_REVOKED\"}");
    }

    private ResultActions cancel(Session admin, String target) throws Exception {
        return api.post(admin, "/api/v1/admin/" + target + "/cancel", "{\"reason\":\"Shubhali\"}");
    }

    private BlockingQueue<String> connect(String authorization) {
        BlockingQueue<String> received = new LinkedBlockingQueue<>();
        http.newWebSocketBuilder()
                .header("Authorization", authorization)
                .buildAsync(
                        URI.create("ws://127.0.0.1:" + port + "/ws"),
                        new WebSocket.Listener() {
                            @Override
                            public CompletionStage<?> onText(
                                    WebSocket socket, CharSequence text, boolean last) {
                                received.add(text.toString());
                                socket.request(1);
                                return null;
                            }
                        })
                .orTimeout(5, TimeUnit.SECONDS)
                .join();
        return received;
    }

    /**
     * E'lon uchun fon qidiruvi kechiksa, keyin chiqqan safarni ham topib, ortiqcha xabar yuboradi.
     */
    private void awaitDriversSearched() {
        await().untilAsserted(() ->
                assertThat(
                                jdbc.sql(
                                                """
                                                select count(*) from event_publication
                                                where listener_id like '%NewRideRequestListener%'
                                                """)
                                        .query(Long.class)
                                        .single())
                        .isZero());
    }

    /** Avvalgi e'londan qolgan, alohida oqimda kechikib kelgan moslik xabari hisobga olinmaydi. */
    private static void awaitSignal(BlockingQueue<String> received, String type)
            throws InterruptedException {
        String signal = next(received);
        while (signal != null && signal.contains("_FOUND")) {
            signal = next(received);
        }
        assertThat(signal).isEqualTo("{\"type\":\"" + type + "\"}");
    }

    private static String next(BlockingQueue<String> received) throws InterruptedException {
        return received.poll(5, TimeUnit.SECONDS);
    }

    private String publish() throws Exception {
        String body =
                """
                {"start":{"lat":41.30,"lon":69.20},"end":{"lat":41.30,"lon":69.30},
                 "departAt":"%s","seats":3,"radiusKm":1,"pricePerPerson":15000}
                """
                        .formatted(Instant.now().plus(Duration.ofHours(5)));
        return ApiClient.idOf(api.post(driver, "/api/v1/trips", body));
    }

    private String request() throws Exception {
        String body =
                """
                {"pickup":{"lat":41.30,"lon":69.22},"dropoff":{"lat":41.30,"lon":69.27},
                 "departAt":"%s","partySize":1,"pricePerPerson":9000}
                """
                        .formatted(Instant.now().plus(Duration.ofHours(5)));
        return ApiClient.idOf(api.post(passenger, "/api/v1/ride-requests", body));
    }
}
