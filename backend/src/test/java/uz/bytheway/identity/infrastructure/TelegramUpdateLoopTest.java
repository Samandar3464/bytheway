package uz.bytheway.identity.infrastructure;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.doThrow;
import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;

import com.jayway.jsonpath.JsonPath;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.net.URI;
import java.nio.charset.StandardCharsets;
import java.time.Duration;
import java.util.List;
import java.util.Locale;
import java.util.Queue;
import java.util.UUID;
import java.util.concurrent.ConcurrentLinkedQueue;
import java.util.concurrent.CopyOnWriteArrayList;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.springframework.boot.test.system.CapturedOutput;
import org.springframework.boot.test.system.OutputCaptureExtension;
import uz.bytheway.identity.application.BotUser;
import uz.bytheway.identity.application.LoginBotConversation;

/** Telegram o'rnida mahalliy server: so'rov tanasi, xabarlar tartibi va uzilish tekshiriladi. */
@ExtendWith(OutputCaptureExtension.class)
class TelegramUpdateLoopTest {

    private static final int PATIENCE_MILLIS = 5_000;
    private static final String REQUEST = "0b5f7c1e-3f0a-4c55-9d0e-0d6a6e5f9a11";
    private static final BotUser ALI = new BotUser("7", "Ali Valiyev", Locale.of("ru"));

    private final Queue<String> updates = new ConcurrentLinkedQueue<>();
    private final List<String> polls = new CopyOnWriteArrayList<>();
    private final List<String> sent = new CopyOnWriteArrayList<>();
    private final LoginBotConversation conversation = mock(LoginBotConversation.class);
    private volatile int failuresLeft;
    private volatile int sendStatus = 200;
    private HttpServer telegram;
    private TelegramBotClient client;
    private TelegramUpdateLoop loop;

    @BeforeEach
    void startTelegram() throws IOException {
        telegram = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
        telegram.createContext(
                "/bot1:secret/getMe",
                exchange -> reply(exchange, 200, "{\"username\":\"bytheway_bot\"}"));
        telegram.createContext("/bot1:secret/getUpdates", this::replyWithUpdates);
        telegram.createContext(
                "/bot1:secret/sendMessage",
                exchange -> {
                    sent.add(bodyOf(exchange));
                    reply(exchange, sendStatus, "{\"message_id\":1}");
                });
        telegram.start();
        TelegramBotProperties properties = properties("1:secret");
        client = new TelegramBotClient(properties);
        loop = new TelegramUpdateLoop(properties, client, new TelegramUpdateHandler(conversation));
    }

    @AfterEach
    void stopTelegram() {
        loop.stop();
        telegram.stop(0);
    }

    @Test
    void passesStartAndContactToConversation() {
        updates.add(update(10, "private", "\"text\":\"/start " + REQUEST + "\""));
        updates.add(
                update(
                        11,
                        "private",
                        "\"contact\":{\"phone_number\":\"998 90 1234567\",\"user_id\":7}"));

        loop.start();

        verify(conversation, timeout(PATIENCE_MILLIS)).started(ALI, UUID.fromString(REQUEST));
        verify(conversation, timeout(PATIENCE_MILLIS)).contactShared(ALI, "7", "+998901234567");
        assertThat(client.username()).contains("bytheway_bot");
    }

    @Test
    void contactWithoutTelegramAccountHasNoOwner() {
        updates.add(update(10, "private", "\"contact\":{\"phone_number\":\"+998901234567\"}"));

        loop.start();

        verify(conversation, timeout(PATIENCE_MILLIS)).contactShared(ALI, "", "+998901234567");
    }

    @Test
    void ignoresGroupsAndAnswersOtherText() {
        updates.add(update(10, "group", "\"text\":\"/start " + REQUEST + "\""));
        updates.add(update(11, "private", "\"text\":\"/start notogri\""));

        loop.start();

        verify(conversation, timeout(PATIENCE_MILLIS)).anythingElse(ALI);
        verify(conversation, never()).started(any(), any());
    }

    @Test
    void brokenUpdateIsSkippedAndNotAskedAgain() {
        doThrow(new IllegalStateException("xato")).when(conversation).anythingElse(any());
        updates.add(update(10, "private", "\"text\":\"salom\""));
        updates.add(update(11, "private", "\"text\":\"/start " + REQUEST + "\""));

        loop.start();

        verify(conversation, timeout(PATIENCE_MILLIS)).started(eq(ALI), any());
        verify(conversation).anythingElse(ALI);
        assertThat(polls).last().satisfies(body -> assertThat(offsetOf(body)).isPositive());
    }

    @Test
    void recoversAfterOutageWithoutLoggingToken(CapturedOutput output) {
        failuresLeft = 2;
        updates.add(update(10, "private", "\"text\":\"salom\""));

        loop.start();

        verify(conversation, timeout(PATIENCE_MILLIS)).anythingElse(ALI);
        assertThat(output).contains("HTTP 502").doesNotContain("secret");
    }

    @Test
    void asksForPhoneWithButtonAndRemovesItAfterwards() {
        assertThat(client.askPhone("7", "Raqam?", "Yuborish")).isTrue();
        assertThat(client.send("7", "Kod")).isTrue();

        assertThat(
                        JsonPath.<Boolean>read(
                                sent.get(0), "$.reply_markup.keyboard[0][0].request_contact"))
                .isTrue();
        assertThat(JsonPath.<Boolean>read(sent.get(1), "$.reply_markup.remove_keyboard")).isTrue();
        assertThat(JsonPath.<String>read(sent.get(1), "$.chat_id")).isEqualTo("7");
    }

    @Test
    void reportsUndeliveredMessage(CapturedOutput output) {
        sendStatus = 403;
        assertThat(client.send("7", "Kod")).isFalse();
        telegram.stop(0);
        assertThat(client.send("7", "Kod")).isFalse();

        assertThat(output).doesNotContain("secret");
    }

    @Test
    void staysOffWithoutToken() {
        TelegramBotProperties properties = properties("");
        TelegramUpdateLoop silent =
                new TelegramUpdateLoop(
                        properties,
                        new TelegramBotClient(properties),
                        new TelegramUpdateHandler(conversation));

        silent.start();

        assertThat(silent.isRunning()).isFalse();
    }

    private TelegramBotProperties properties(String token) {
        return new TelegramBotProperties(
                token,
                URI.create("http://localhost:" + telegram.getAddress().getPort()),
                Duration.ofSeconds(1),
                Duration.ofSeconds(2),
                Duration.ofSeconds(1),
                Duration.ofMillis(10));
    }

    private void replyWithUpdates(HttpExchange exchange) throws IOException {
        polls.add(bodyOf(exchange));
        if (failuresLeft > 0) {
            failuresLeft--;
            reply(exchange, 502, "null");
            return;
        }
        String update = updates.poll();
        if (update == null) {
            pauseLikeLongPoll();
        }
        reply(exchange, 200, "[" + (update == null ? "" : update) + "]");
    }

    private static void pauseLikeLongPoll() {
        try {
            Thread.sleep(50);
        } catch (InterruptedException exception) {
            Thread.currentThread().interrupt();
        }
    }

    private static String update(int id, String chatType, String content) {
        return """
        {"update_id":%d,"message":{"message_id":1,"date":1,
        "from":{"id":7,"is_bot":false,"first_name":"Ali","last_name":"Valiyev",
        "language_code":"ru"},"chat":{"id":7,"type":"%s"},%s}}
        """
                .formatted(id, chatType, content);
    }

    private static int offsetOf(String body) {
        return JsonPath.<Integer>read(body, "$.offset");
    }

    private static String bodyOf(HttpExchange exchange) throws IOException {
        return new String(exchange.getRequestBody().readAllBytes(), StandardCharsets.UTF_8);
    }

    private static void reply(HttpExchange exchange, int status, String result) throws IOException {
        byte[] bytes =
                "{\"ok\":%s,\"result\":%s}"
                        .formatted(status == 200, result)
                        .getBytes(StandardCharsets.UTF_8);
        exchange.getResponseHeaders().add("Content-Type", "application/json");
        exchange.sendResponseHeaders(status, bytes.length);
        exchange.getResponseBody().write(bytes);
        exchange.close();
    }
}
