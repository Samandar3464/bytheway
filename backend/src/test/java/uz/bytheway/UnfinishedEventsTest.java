package uz.bytheway;

import static org.assertj.core.api.Assertions.assertThat;
import static org.awaitility.Awaitility.await;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;

import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.context.TestPropertySource;
import org.springframework.test.context.bean.override.mockito.MockitoSpyBean;
import tools.jackson.databind.json.JsonMapper;
import uz.bytheway.notification.application.LiveChannel;
import uz.bytheway.notification.application.Signal;
import uz.bytheway.offer.OfferReceived;

@IntegrationTest
@TestPropertySource(properties = "spring.modulith.events.staleness.check-interval=1s")
class UnfinishedEventsTest {

    @Autowired UnfinishedEvents unfinished;
    @Autowired JdbcClient jdbc;
    @Autowired JsonMapper json;
    @MockitoSpyBean LiveChannel channel;

    @Test
    void sendsMessageLeftByStoppedServerButNotOutdatedOne() {
        UUID waiting = UUID.randomUUID();
        UUID outdated = UUID.randomUUID();
        leaveUnsent(waiting, Duration.ofMinutes(5));
        leaveUnsent(outdated, Duration.ofHours(2));

        await().untilAsserted(() -> {
            unfinished.resend();
            assertThat(unsentCount()).isZero();
        });

        verify(channel).send(waiting, Signal.OFFER_RECEIVED);
        verify(channel, never()).send(eq(outdated), any());
    }

    private void leaveUnsent(UUID recipientId, Duration age) {
        Timestamp publishedAt = Timestamp.from(Instant.now().minus(age));
        jdbc.sql(
                        """
                        insert into event_publication (id, listener_id, event_type, serialized_event,
                                                       publication_date, status, completion_attempts)
                        values (?, ?, ?, ?, ?, 'PROCESSING', 1)
                        """)
                .param(UUID.randomUUID())
                .param(
                        "uz.bytheway.notification.application.SignalListener.on(%s)"
                                .formatted(OfferReceived.class.getName()))
                .param(OfferReceived.class.getName())
                .param(json.writeValueAsString(new OfferReceived(UUID.randomUUID(), recipientId)))
                .param(publishedAt)
                .update();
    }

    private long unsentCount() {
        return jdbc.sql("select count(*) from event_publication").query(Long.class).single();
    }
}
