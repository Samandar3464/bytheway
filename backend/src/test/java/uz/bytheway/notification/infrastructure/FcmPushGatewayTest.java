package uz.bytheway.notification.infrastructure;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.jayway.jsonpath.JsonPath;
import com.nimbusds.jose.crypto.RSASSAVerifier;
import com.nimbusds.jwt.SignedJWT;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.URI;
import java.net.URLDecoder;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.KeyPair;
import java.security.KeyPairGenerator;
import java.security.interfaces.RSAPublicKey;
import java.time.Clock;
import java.time.Duration;
import java.util.ArrayList;
import java.util.Base64;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import tools.jackson.databind.json.JsonMapper;
import uz.bytheway.notification.application.PushGateway;
import uz.bytheway.notification.application.PushGateway.Result;
import uz.bytheway.notification.application.PushMessage;
import uz.bytheway.notification.application.Signal;

/** Google o'rnida mahalliy server: imzo, so'rov tanasi va xato javoblari tekshiriladi. */
class FcmPushGatewayTest {

    private static final PushMessage MESSAGE =
            new PushMessage(Signal.OFFER_RECEIVED, "Yangi narx taklifi keldi");

    @TempDir Path folder;

    private final JsonMapper json = JsonMapper.builder().build();
    private final List<String> tokenRequests = new ArrayList<>();
    private final List<String> sent = new ArrayList<>();
    private final List<String> authorizations = new ArrayList<>();
    private int fcmStatus = 200;
    private HttpServer google;
    private KeyPair keys;

    @BeforeEach
    void startGoogle() throws Exception {
        KeyPairGenerator generator = KeyPairGenerator.getInstance("RSA");
        generator.initialize(2048);
        keys = generator.generateKeyPair();
        google = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
        google.createContext(
                "/token",
                exchange -> {
                    tokenRequests.add(bodyOf(exchange));
                    reply(exchange, 200, "{\"access_token\":\"google-1\",\"expires_in\":3600}");
                });
        google.createContext(
                "/v1/projects/test-project/messages:send",
                exchange -> {
                    authorizations.add(exchange.getRequestHeaders().getFirst("Authorization"));
                    sent.add(bodyOf(exchange));
                    reply(exchange, fcmStatus, "{}");
                });
        google.start();
    }

    @AfterEach
    void stopGoogle() {
        google.stop(0);
    }

    @Test
    void sendsNotificationToInstallation() throws Exception {
        assertThat(gateway().send("phone-1", MESSAGE)).isEqualTo(Result.SENT);

        assertThat(authorizations).containsExactly("Bearer google-1");
        String body = sent.getFirst();
        assertThat(JsonPath.<String>read(body, "$.message.fid")).isEqualTo("phone-1");
        assertThat(JsonPath.<String>read(body, "$.message.notification.title"))
                .isEqualTo("Yangi narx taklifi keldi");
        assertThat(JsonPath.<String>read(body, "$.message.data.type")).isEqualTo("OFFER_RECEIVED");
        assertThat(JsonPath.<String>read(body, "$.message.android.ttl")).isEqualTo("3600s");
    }

    @Test
    void signsTokenRequestWithServiceAccountKey() throws Exception {
        gateway().send("phone-1", MESSAGE);

        String form = URLDecoder.decode(tokenRequests.getFirst(), StandardCharsets.UTF_8);
        SignedJWT assertion = SignedJWT.parse(form.replaceAll(".*assertion=|&.*", ""));
        assertThat(assertion.verify(new RSASSAVerifier((RSAPublicKey) keys.getPublic()))).isTrue();
        assertThat(assertion.getJWTClaimsSet().getIssuer()).isEqualTo("push@test-project");
        assertThat(assertion.getJWTClaimsSet().getAudience()).containsExactly(url("/token"));
    }

    @Test
    void reusesAccessToken() throws Exception {
        PushGateway gateway = gateway();

        gateway.send("phone-1", MESSAGE);
        gateway.send("phone-2", MESSAGE);

        assertThat(tokenRequests).hasSize(1);
        assertThat(sent).hasSize(2);
    }

    @Test
    void reportsUnregisteredInstallation() throws Exception {
        fcmStatus = 404;

        assertThat(gateway().send("phone-1", MESSAGE)).isEqualTo(Result.UNREGISTERED);
    }

    @Test
    void survivesFirebaseOutage() throws Exception {
        fcmStatus = 503;
        PushGateway gateway = gateway();

        assertThat(gateway.send("phone-1", MESSAGE)).isEqualTo(Result.FAILED);
        google.stop(0);
        assertThat(gateway.send("phone-1", MESSAGE)).isEqualTo(Result.FAILED);
    }

    @Test
    void staysOffWithoutKeyFile() throws Exception {
        assertThat(gateway(folder.resolve("missing.json")).send("phone-1", MESSAGE))
                .isEqualTo(Result.FAILED);
        assertThat(sent).isEmpty();
    }

    @Test
    void doesNotRevealBrokenKey() throws Exception {
        Path file = folder.resolve("broken.json");
        Files.writeString(
                file,
                json.writeValueAsString(Map.of("private_key", "secret-part", "project_id", "p")));

        assertThatThrownBy(() -> gateway(file)).hasNoCause().hasMessageNotContaining("secret-part");
    }

    private PushGateway gateway() throws IOException {
        String pem =
                "-----BEGIN PRIVATE KEY-----\n"
                        + Base64.getMimeEncoder().encodeToString(keys.getPrivate().getEncoded())
                        + "\n-----END PRIVATE KEY-----\n";
        Path file = folder.resolve("key.json");
        Files.writeString(
                file,
                json.writeValueAsString(
                        Map.of(
                                "type", "service_account",
                                "project_id", "test-project",
                                "client_email", "push@test-project",
                                "private_key", pem,
                                "token_uri", url("/token"))));
        return gateway(file);
    }

    private PushGateway gateway(Path file) throws IOException {
        PushProperties properties =
                new PushProperties(
                        file,
                        URI.create(url("")),
                        Duration.ofSeconds(1),
                        Duration.ofSeconds(2),
                        Duration.ofHours(1));
        return new PushConfig().pushGateway(properties, json, Clock.systemUTC());
    }

    private String url(String path) {
        return "http://localhost:" + google.getAddress().getPort() + path;
    }

    private static String bodyOf(HttpExchange exchange) throws IOException {
        return new String(exchange.getRequestBody().readAllBytes(), StandardCharsets.UTF_8);
    }

    private static void reply(HttpExchange exchange, int status, String body) throws IOException {
        byte[] bytes = body.getBytes(StandardCharsets.UTF_8);
        exchange.getResponseHeaders().add("Content-Type", "application/json");
        exchange.sendResponseHeaders(status, bytes.length);
        exchange.getResponseBody().write(bytes);
        exchange.close();
    }
}
