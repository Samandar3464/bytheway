package uz.bytheway.mapusage;

import static org.assertj.core.api.Assertions.assertThat;
import static org.awaitility.Awaitility.await;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import java.util.stream.Stream;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.FakeLoginBot;
import uz.bytheway.IntegrationTest;

@IntegrationTest
class MapUsageApiTest {

    private static final String OPENINGS = "/api/v1/map-openings";

    @Autowired ApiClient api;
    @Autowired FakeLoginBot bot;
    @Autowired JdbcClient jdbc;

    @BeforeEach
    void alertAtTwoUsers() throws Exception {
        jdbc.sql("delete from map_openings").update();
        jdbc.sql("delete from map_usage_alerts").update();
        setAlertAt(2);
        api.loginAdmin();
        bot.send("admin", "");
    }

    @AfterEach
    void restoreLimit() {
        setAlertAt(800);
    }

    @Test
    void countsEachPersonOnceADay() throws Exception {
        Session user = api.loginNewUser();

        open(user);
        open(user);

        assertThat(jdbc.sql("select count(*) from map_openings").query(Integer.class).single())
                .isEqualTo(1);
        assertThat(alerts()).isZero();
    }

    @Test
    void tellsAdministratorWhenTheLimitIsNear() throws Exception {
        open(api.loginNewUser());
        open(api.loginNewUser());

        await().untilAsserted(() ->
                assertThat(bot.lastMessage("admin")).contains("2 kishi").contains("1 000"));
    }

    @Test
    void parallelOpeningsAlertOnlyOnce() throws Exception {
        Session first = api.loginNewUser();
        Session second = api.loginNewUser();
        Session third = api.loginNewUser();
        try (var threads = Executors.newFixedThreadPool(3)) {
            var openings =
                    Stream.of(first, second, third)
                            .map(user -> (Callable<Void>) () -> open(user))
                            .toList();
            for (var opening : threads.invokeAll(openings)) {
                opening.get();
            }
        }

        assertThat(alerts()).isEqualTo(1);
    }

    private Void open(Session user) throws Exception {
        api.post(user, OPENINGS, "{}").andExpect(status().isNoContent());
        return null;
    }

    private int alerts() {
        return jdbc.sql("select count(*) from map_usage_alerts").query(Integer.class).single();
    }

    private void setAlertAt(int users) {
        jdbc.sql("update app_settings set value = ? where name = 'map_users_alert'")
                .param(users)
                .update();
    }
}
