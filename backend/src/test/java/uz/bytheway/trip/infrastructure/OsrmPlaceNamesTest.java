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
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.application.PlaceNames;

@ExtendWith(OutputCaptureExtension.class)
class OsrmPlaceNamesTest {

    private static final GeoPoint POINT = new GeoPoint(41.311081, 69.240562);

    private final AtomicReference<String> requested = new AtomicReference<>();
    private HttpServer osrm;
    private String body = "";

    @BeforeEach
    void startServer() throws Exception {
        osrm = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
        osrm.createContext(
                "/",
                exchange -> {
                    requested.set(exchange.getRequestURI().toString());
                    byte[] reply = body.getBytes(StandardCharsets.UTF_8);
                    exchange.getResponseHeaders().add("Content-Type", "application/json");
                    exchange.sendResponseHeaders(200, reply.length);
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
    void takesNearestStreetThatHasName() {
        body =
                """
                {"code":"Ok","waypoints":[{"name":"","distance":4.1},
                 {"name":"Bunyodkor shoh ko'chasi","distance":85.5},
                 {"name":"Muqimiy ko'chasi","distance":120}]}
                """;

        assertThat(places().nearestStreet(POINT)).contains("Bunyodkor shoh ko'chasi");
        // Nuqta va vergul manzilda kodlanmasa ham, kodlansa ham OSRM bir xil tushunadi
        assertThat(requested.get())
                .matches("/nearest/v1/driving/69\\.240562(,|%2C)41\\.311081\\?number=50");
    }

    @Test
    void tidiesNameTypedByDifferentPeople() {
        body =
                """
                {"code":"Ok","waypoints":[{"name":"Katta Qa\\u02BBni\\u200B ko\\u2018chasi","distance":48}]}
                """;

        assertThat(places().nearestStreet(POINT)).contains("Katta Qa'ni ko'chasi");
    }

    @Test
    void ignoresStreetThatIsTooFar() {
        body =
                """
                {"code":"Ok","waypoints":[{"name":"","distance":4.1},
                 {"name":"Muqimiy ko'chasi","distance":301}]}
                """;

        assertThat(places().nearestStreet(POINT)).isEmpty();
    }

    @Test
    void outageIsReportedWithoutLoggingCoordinates(CapturedOutput output) {
        osrm.stop(0);

        assertThatThrownBy(() -> places().nearestStreet(POINT))
                .isInstanceOf(PlaceNames.Unavailable.class);
        assertThat(output).contains("OSRM ko'cha nomini bermadi").doesNotContain("69.24");
    }

    private OsrmPlaceNames places() {
        URI url = URI.create("http://127.0.0.1:" + osrm.getAddress().getPort());
        Duration timeout = Duration.ofMillis(500);
        return new OsrmPlaceNames(
                new OsrmProperties(
                        url, timeout, timeout, 1000, new OsrmProperties.PlaceName(50, 300)));
    }
}
