package uz.bytheway.notification;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.after;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.timeout;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.transaction.support.TransactionTemplate;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;
import uz.bytheway.notification.application.PushGateway;
import uz.bytheway.notification.application.PushMessage;
import uz.bytheway.notification.application.Signal;
import uz.bytheway.offer.OfferClosed;
import uz.bytheway.offer.OfferReceived;

@IntegrationTest
class PushApiTest {

    private static final int WAIT_MS = 5_000;

    @Autowired ApiClient api;
    @Autowired JdbcClient jdbc;
    @Autowired ApplicationEventPublisher events;
    @Autowired TransactionTemplate transactions;
    @MockitoBean PushGateway gateway;

    private final String phone = UUID.randomUUID().toString();
    private Session user;

    @BeforeEach
    void prepare() throws Exception {
        when(gateway.send(any(), any())).thenReturn(PushGateway.Result.SENT);
        user = api.loginNewUser();
    }

    @Test
    void pushesOfferToRegisteredPhone() throws Exception {
        register(user, phone);

        publish(new OfferReceived(UUID.randomUUID(), idOf(user)));

        verify(gateway, timeout(WAIT_MS))
                .send(phone, new PushMessage(Signal.OFFER_RECEIVED, "Yangi narx taklifi keldi"));
    }

    @Test
    void writesPushInProfileLanguage() throws Exception {
        register(user, phone);
        api.put(
                        user,
                        "/api/v1/me",
                        """
                        {"firstName":"Ali","lastName":"Valiyev","birthDate":"1998-03-15",
                         "language":"RU"}\
                        """)
                .andExpect(status().isOk());

        publish(new OfferReceived(UUID.randomUUID(), idOf(user)));

        verify(gateway, timeout(WAIT_MS))
                .send(phone, new PushMessage(Signal.OFFER_RECEIVED, "Новое предложение цены"));
    }

    @Test
    void doesNotPushSilentSignal() throws Exception {
        register(user, phone);

        publish(new OfferClosed(UUID.randomUUID(), idOf(user), idOf(user)));

        verify(gateway, after(500).never()).send(any(), any());
    }

    @Test
    void phoneFollowsLastSignedInUser() throws Exception {
        Session next = api.loginNewUser();
        register(user, phone);
        register(next, phone);

        publish(new OfferReceived(UUID.randomUUID(), idOf(next)));
        verify(gateway, timeout(WAIT_MS)).send(eq(phone), any());

        publish(new OfferReceived(UUID.randomUUID(), idOf(user)));
        verify(gateway, after(500).times(1)).send(any(), any());
    }

    @Test
    void forgetsUnregisteredPhone() throws Exception {
        when(gateway.send(any(), any())).thenReturn(PushGateway.Result.UNREGISTERED);
        register(user, phone);

        publish(new OfferReceived(UUID.randomUUID(), idOf(user)));
        verify(gateway, timeout(WAIT_MS)).send(eq(phone), any());

        long deadline = System.nanoTime() + WAIT_MS * 1_000_000L;
        while (isRegistered() && System.nanoTime() < deadline) {
            Thread.sleep(20);
        }
        assertThat(isRegistered()).isFalse();
    }

    @Test
    void rejectsBlankInstallationId() throws Exception {
        api.post(user, "/api/v1/push-devices", "{\"installationId\":\" \"}")
                .andExpect(status().isBadRequest());
        verify(gateway, never()).send(any(), any());
    }

    private void publish(Object event) {
        transactions.executeWithoutResult(status -> events.publishEvent(event));
    }

    private void register(Session session, String installationId) throws Exception {
        api.post(
                        session,
                        "/api/v1/push-devices",
                        "{\"installationId\":\"%s\"}".formatted(installationId))
                .andExpect(status().isNoContent());
    }

    private UUID idOf(Session session) throws Exception {
        String profile =
                api.get(session, "/api/v1/me").andReturn().getResponse().getContentAsString();
        return UUID.fromString(JsonPath.read(profile, "$.id"));
    }

    private boolean isRegistered() {
        return jdbc.sql("select count(*) from push_devices where installation_id = ?")
                        .param(phone)
                        .query(Long.class)
                        .single()
                > 0;
    }
}
