package uz.bytheway.notification.infrastructure;

import java.net.URI;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.MediaType;
import org.springframework.web.client.HttpClientErrorException;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestClientResponseException;
import uz.bytheway.notification.application.PushGateway;
import uz.bytheway.notification.application.PushMessage;

/** Firebase Cloud Messaging, HTTP v1. */
class FcmPushGateway implements PushGateway {

    private static final Logger log = LoggerFactory.getLogger(FcmPushGateway.class);

    /** Mobil ilova shu nomli kanalni ochadi, aks holda xabar ovozsiz chiqadi. */
    private static final String CHANNEL_ID = "trip_updates";

    private final RestClient http;
    private final GoogleAccessTokens tokens;
    private final URI sendUri;
    private final String timeToLive;

    FcmPushGateway(
            RestClient http,
            GoogleAccessTokens tokens,
            ServiceAccount account,
            PushProperties properties) {
        this.http = http;
        this.tokens = tokens;
        this.sendUri =
                properties
                        .fcmUrl()
                        .resolve("/v1/projects/" + account.projectId() + "/messages:send");
        this.timeToLive = properties.timeToLive().toSeconds() + "s";
    }

    /** Qayta urinilmaydi: javob yo'qolgan bo'lsa, foydalanuvchi bir xabarni ikki marta olardi. */
    @Override
    public Result send(String installationId, PushMessage message) {
        try {
            http.post()
                    .uri(sendUri)
                    .headers(headers -> headers.setBearerAuth(tokens.current()))
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(Map.of("message", body(installationId, message)))
                    .retrieve()
                    .toBodilessEntity();
            return Result.SENT;
        } catch (HttpClientErrorException.NotFound exception) {
            return Result.UNREGISTERED;
        } catch (RestClientResponseException exception) {
            log.warn("Push yuborilmadi: HTTP {}", exception.getStatusCode().value());
        } catch (RestClientException exception) {
            log.warn("Push yuborilmadi: {}", exception.getClass().getSimpleName());
        }
        return Result.FAILED;
    }

    private Map<String, Object> body(String installationId, PushMessage message) {
        String signal = message.signal().name();
        return Map.of(
                "fid",
                installationId,
                "notification",
                Map.of("title", message.text()),
                "data",
                Map.of("type", signal),
                "android",
                Map.of(
                        "priority",
                        "HIGH",
                        "ttl",
                        timeToLive,
                        // Bir turdagi yangi xabar eskisining o'rniga chiqadi
                        "notification",
                        Map.of("channel_id", CHANNEL_ID, "tag", signal)));
    }
}
