package uz.bytheway.notification.infrastructure;

import java.io.IOException;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.TaskScheduler;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.stereotype.Component;
import org.springframework.web.socket.CloseStatus;
import org.springframework.web.socket.TextMessage;
import org.springframework.web.socket.WebSocketSession;
import org.springframework.web.socket.handler.ConcurrentWebSocketSessionDecorator;
import org.springframework.web.socket.handler.SessionLimitExceededException;
import org.springframework.web.socket.handler.TextWebSocketHandler;
import uz.bytheway.notification.application.LiveChannel;
import uz.bytheway.notification.application.Signal;

/**
 * Shu serverga ulangan ilovalar. Ulanish uzilsa signal yo'qoladi, lekin ma'lumot emas: ilova qayta
 * ulanganda holatni API'dan oladi.
 */
@Component
class LiveSessions extends TextWebSocketHandler implements LiveChannel {

    private static final Logger log = LoggerFactory.getLogger(LiveSessions.class);
    private static final int SEND_TIME_LIMIT_MS = 5_000;
    private static final int BUFFER_LIMIT_BYTES = 8_192;

    private final Map<UUID, Map<String, WebSocketSession>> sessions = new ConcurrentHashMap<>();
    private final TaskScheduler scheduler;

    LiveSessions(TaskScheduler scheduler) {
        this.scheduler = scheduler;
    }

    @Override
    public void afterConnectionEstablished(WebSocketSession session) {
        WebSocketSession concurrent =
                new ConcurrentWebSocketSessionDecorator(
                        session, SEND_TIME_LIMIT_MS, BUFFER_LIMIT_BYTES);
        sessions.compute(
                userOf(session),
                (user, open) -> {
                    Map<String, WebSocketSession> all =
                            open == null ? new ConcurrentHashMap<>() : open;
                    all.put(session.getId(), concurrent);
                    return all;
                });
        // Token muddati ulanishga ham tegishli, ilova yangi token bilan qayta ulanadi
        scheduler.schedule(() -> close(concurrent), expiryOf(session));
    }

    @Override
    public void afterConnectionClosed(WebSocketSession session, CloseStatus status) {
        sessions.computeIfPresent(
                userOf(session),
                (user, open) -> {
                    open.remove(session.getId());
                    return open.isEmpty() ? null : open;
                });
    }

    @Override
    public void send(UUID userId, Signal signal) {
        TextMessage message = new TextMessage("{\"type\":\"%s\"}".formatted(signal));
        sessions.getOrDefault(userId, Map.of()).values().forEach(session -> send(session, message));
    }

    private static void send(WebSocketSession session, TextMessage message) {
        try {
            session.sendMessage(message);
        } catch (IOException | IllegalStateException | SessionLimitExceededException exception) {
            log.debug("Signal yetmadi: {}", exception.getClass().getSimpleName());
            close(session);
        }
    }

    private static void close(WebSocketSession session) {
        try {
            session.close();
        } catch (IOException exception) {
            log.debug("Ulanish yopilmadi: {}", exception.getClass().getSimpleName());
        }
    }

    private static UUID userOf(WebSocketSession session) {
        return UUID.fromString(authenticationOf(session).getToken().getSubject());
    }

    private static Instant expiryOf(WebSocketSession session) {
        return authenticationOf(session).getToken().getExpiresAt();
    }

    private static JwtAuthenticationToken authenticationOf(WebSocketSession session) {
        if (session.getPrincipal() instanceof JwtAuthenticationToken authentication) {
            return authentication;
        }
        throw new IllegalStateException("Ulanish tokensiz ochilgan");
    }
}
