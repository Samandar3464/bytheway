package uz.bytheway.trip.infrastructure;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.sun.net.httpserver.HttpServer;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.concurrent.atomic.AtomicReference;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.domain.PlannedRoute;

@ExtendWith(OutputCaptureExtension.class)
class OsrmRoutePlannerTest {

    private static final GeoPoint START = new GeoPoint(41.311081, 69.240562);
    private static final GeoPoint END = new GeoPoint(41.326142, 69.228333);

    private final AtomicReference<String> requested = new AtomicReference<>();
    private HttpServer osrm;
    private int status = 200;
    private String body = "";
    private Duration delay = Duration.ZERO;

    @BeforeEach
    void startServer() throws Exception {
        osrm = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
        osrm.createContext(
                "/",
                exchange -> {
                    requested.set(exchange.getRequestURI().toString());
                    byte[] reply = body.getBytes(StandardCharsets.UTF_8);
                    sleep(delay);
                    exchange.getResponseHeaders().add("Content-Type", "application/json");
                    exchange.sendResponseHeaders(status, reply.length);
                    exchange.getResponseBody().write(reply);
                    exchange.close();
                });
        osrm.start();
    }

    @AfterEach
    void stopServer() {
        osrm.stop(0);
    }

    @Test
    void readsRouteInLongitudeLatitudeOrder() {
        body =
                """
                {"code":"Ok","routes":[{"distance":2140.4,"duration":300.6,"geometry":
                 {"type":"LineString","coordinates":[[69.240562,41.311081],[69.228333,41.326142]]}}]}
                """;

        PlannedRoute route = planner().plan(START, END);

        assertThat(route.distanceMeters()).isEqualTo(2140);
        assertThat(route.duration()).isEqualTo(Duration.ofSeconds(301));
        assertThat(GeoPoint.from(route.path().getStartPoint())).isEqualTo(START);
        assertThat(requested.get())
                .startsWith("/route/v1/driving/69.240562,41.311081;69.228333,41.326142?")
                .contains("radiuses=1000;1000");
    }

    @Test
    void reportsPointsWithoutRoad() {
        status = 400;
        body = "{\"code\":\"NoSegment\",\"message\":\"Could not find a matching segment\"}";

        assertFailsWith("ROUTE_NOT_FOUND");
    }

    @Test
    void reportsOutageWithoutLoggingCoordinates(CapturedOutput output) {
        osrm.stop(0);

        assertFailsWith("ROUTING_UNAVAILABLE");
        assertThat(output).contains("OSRM javob bermadi").doesNotContain("69.24");
    }

    @Test
    void doesNotWaitForSlowServer() {
        delay = Duration.ofSeconds(2);

        assertFailsWith("ROUTING_UNAVAILABLE");
    }

    private void assertFailsWith(String code) {
        assertThatThrownBy(() -> planner().plan(START, END))
                .isInstanceOfSatisfying(
                        BusinessException.class, error -> assertThat(error.code()).isEqualTo(code));
    }

    private OsrmRoutePlanner planner() {
        URI url = URI.create("http://127.0.0.1:" + osrm.getAddress().getPort());
        return new OsrmRoutePlanner(
                new OsrmProperties(url, Duration.ofMillis(500), Duration.ofMillis(500), 1000));
    }

    private static void sleep(Duration duration) {
        try {
            Thread.sleep(duration);
        } catch (InterruptedException exception) {
            Thread.currentThread().interrupt();
        }
    }
}
