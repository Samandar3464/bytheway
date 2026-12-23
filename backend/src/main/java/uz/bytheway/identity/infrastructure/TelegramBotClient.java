package uz.bytheway.identity.infrastructure;

import com.fasterxml.jackson.annotation.JsonProperty;
import java.net.http.HttpClient;
import java.time.Duration;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.core.ParameterizedTypeReference;
import org.springframework.http.MediaType;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;
import org.springframework.web.client.RestClientResponseException;
import uz.bytheway.identity.application.LoginBot;

/** Telegram Bot API. Odam kutayotgan so'rovlar qisqa, yangi xabarlarni kutish uzun muddatli. */
@Component
class TelegramBotClient implements LoginBot {

    private static final Logger log = LoggerFactory.getLogger(TelegramBotClient.class);

    private final TelegramBotProperties properties;
    private final RestClient requests;
    private final RestClient polling;
    private volatile String username;

    TelegramBotClient(TelegramBotProperties properties) {
        this.properties = properties;
        HttpClient http =
                HttpClient.newBuilder().connectTimeout(properties.connectTimeout()).build();
        requests = restClient(http, properties, properties.readTimeout());
        polling =
                restClient(
                        http, properties, properties.pollTimeout().plus(properties.readTimeout()));
    }

    private static RestClient restClient(
            HttpClient http, TelegramBotProperties properties, Duration readTimeout) {
        JdkClientHttpRequestFactory factory = new JdkClientHttpRequestFactory(http);
        factory.setReadTimeout(readTimeout);
        return RestClient.builder()
                .requestFactory(factory)
                .baseUrl(properties.apiUrl() + "/bot" + properties.token())
                .build();
    }

    @Override
    public Optional<String> username() {
        return Optional.ofNullable(username);
    }

    void loadUsername() {
        username =
                call(requests, "getMe", Map.of(), new ParameterizedTypeReference<Reply<Me>>() {})
                        .username();
    }

    List<TelegramUpdate> updatesFrom(long offset) {
        Map<String, Object> body =
                Map.of(
                        "offset", offset,
                        "timeout", properties.pollTimeout().toSeconds(),
                        "allowed_updates", List.of("message"));
        return call(
                polling,
                "getUpdates",
                body,
                new ParameterizedTypeReference<Reply<List<TelegramUpdate>>>() {});
    }

    @Override
    public boolean send(String chatId, String text) {
        return sendMessage(chatId, text, Map.of("remove_keyboard", true));
    }

    @Override
    public boolean askPhone(String chatId, String text, String buttonText) {
        Map<String, Object> button = Map.of("text", buttonText, "request_contact", true);
        return sendMessage(
                chatId,
                text,
                Map.of("keyboard", List.of(List.of(button)), "resize_keyboard", true));
    }

    private boolean sendMessage(String chatId, String text, Map<String, Object> keyboard) {
        Map<String, Object> body =
                Map.of("chat_id", chatId, "text", text, "reply_markup", keyboard);
        try {
            call(
                    requests,
                    "sendMessage",
                    body,
                    new ParameterizedTypeReference<Reply<SentMessage>>() {});
            return true;
        } catch (TelegramApiException exception) {
            log.warn("Bot xabari yetmadi. {}", exception.getMessage());
            return false;
        }
    }

    private static <T> T call(
            RestClient http,
            String method,
            Map<String, Object> body,
            ParameterizedTypeReference<Reply<T>> type) {
        try {
            Reply<T> reply =
                    http.post()
                            .uri("/" + method)
                            .contentType(MediaType.APPLICATION_JSON)
                            .body(body)
                            .retrieve()
                            .body(type);
            if (reply == null || reply.result() == null) {
                throw new TelegramApiException(method, "bo'sh javob");
            }
            return reply.result();
        } catch (RestClientResponseException exception) {
            throw new TelegramApiException(method, "HTTP " + exception.getStatusCode().value());
        } catch (RestClientException exception) {
            throw new TelegramApiException(method, exception.getClass().getSimpleName());
        }
    }

    private record Reply<T>(T result) {}

    private record Me(String username) {}

    private record SentMessage(@JsonProperty("message_id") long id) {}
}
