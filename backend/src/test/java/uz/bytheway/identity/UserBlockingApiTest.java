package uz.bytheway.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasItem;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.FakeTelegram;
import uz.bytheway.IntegrationTest;
import uz.bytheway.RideScenario;

@IntegrationTest
class UserBlockingApiTest {

    private static final String USERS = "/api/v1/admin/users";

    @Autowired ApiClient api;
    @Autowired RideScenario rides;
    @Autowired MockMvc mvc;
    @Autowired JdbcClient jdbc;
    @Autowired FakeTelegram telegram;

    private Session admin;

    @BeforeEach
    void prepare() throws Exception {
        rides.closeEverything();
        admin = api.loginAdmin();
    }

    @Test
    void blockedUserIsStoppedAtOnceAndCannotReturn() throws Exception {
        String subject = UUID.randomUUID().toString();
        Session user = api.login(subject, "+998901112233");

        block(user).andExpect(status().isOk()).andExpect(jsonPath("$.status").value("BLOCKED"));

        api.get(user, "/api/v1/trips").andExpect(status().isUnauthorized());
        post("/api/v1/auth/refresh", "{\"refreshToken\":\"%s\"}".formatted(user.refreshToken()))
                .andExpect(status().isUnauthorized());
        logInAgain(subject)
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("USER_BLOCKED"));

        api.post(admin, USERS + "/" + userId(user) + "/unblock", "")
                .andExpect(jsonPath("$.status").value("ACTIVE"))
                .andExpect(jsonPath("$.blockReason").isEmpty());
        logInAgain(subject).andExpect(status().isOk());
    }

    @Test
    void blockingDriverClosesTripsAndBookings() throws Exception {
        Session driver = api.loginApprovedDriver();
        String trip = rides.publish(driver);
        String waiting = rides.agree(driver, trip, api.loginNewUser());
        String onBoard = rides.agree(driver, trip, api.loginNewUser());
        api.post(driver, "/api/v1/trips/" + trip + "/start", "").andExpect(status().isOk());
        api.post(driver, "/api/v1/bookings/" + onBoard + "/pickup", "")
                .andExpect(status().isNoContent());

        block(driver).andExpect(status().isOk());

        assertThat(rides.statusOf("trips", trip)).isEqualTo("CANCELLED");
        assertThat(rides.statusOf("bookings", waiting)).isEqualTo("CANCELLED");
        assertThat(rides.statusOf("bookings", onBoard)).isEqualTo("COMPLETED");
    }

    @Test
    void blockingPassengerFreesTheSeat() throws Exception {
        Session driver = api.loginApprovedDriver();
        Session passenger = api.loginNewUser();
        String trip = rides.publish(driver);
        String booking = rides.agree(driver, trip, passenger);
        String open = rides.request(passenger);

        block(passenger).andExpect(status().isOk());

        assertThat(rides.statusOf("bookings", booking)).isEqualTo("CANCELLED");
        assertThat(rides.statusOf("ride_requests", open)).isEqualTo("CANCELLED");
        assertThat(rides.statusOf("trips", trip)).isEqualTo("PLANNED");
    }

    @Test
    void blockedPhoneIsForgotten() throws Exception {
        Session user = api.loginNewUser();
        String phone = UUID.randomUUID().toString();
        api.post(user, "/api/v1/push-devices", "{\"installationId\":\"%s\"}".formatted(phone))
                .andExpect(status().isNoContent());

        block(user).andExpect(status().isOk());

        assertThat(
                        jdbc.sql("select count(*) from push_devices where installation_id = ?")
                                .param(phone)
                                .query(Integer.class)
                                .single())
                .isZero();
    }

    @Test
    void adminCannotBeBlockedAndUserCannotBlock() throws Exception {
        block(admin)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("ADMIN_CANNOT_BE_BLOCKED"));
        Session user = api.loginNewUser();
        api.post(user, USERS + "/" + userId(user) + "/block", "{\"reason\":\"x\"}")
                .andExpect(status().isForbidden());
    }

    @Test
    void findsUserByPhonePart() throws Exception {
        String phone = "+99893" + (1_000_000 + (int) (Math.random() * 8_999_999));
        Session user = api.login(UUID.randomUUID().toString(), phone);

        api.get(admin, USERS + "?query=" + phone.substring(4))
                .andExpect(jsonPath("$.items[*].id", contains(userId(user))));
        api.get(admin, USERS + "?query=ALI&size=100")
                .andExpect(jsonPath("$.items[*].id", hasItem(userId(user))));
    }

    private ResultActions block(Session user) throws Exception {
        return api.post(
                admin, USERS + "/" + userId(user) + "/block", "{\"reason\":\"Qo'pol muomala\"}");
    }

    private static String userId(Session user) {
        String payload = user.authorization().split("\\.")[1];
        return JsonPath.read(new String(java.util.Base64.getUrlDecoder().decode(payload)), "$.sub");
    }

    private ResultActions logInAgain(String subject) throws Exception {
        return post(
                "/api/v1/auth/telegram",
                ApiClient.loginBody(telegram.tokenFor(subject, "+998901112233")));
    }

    private ResultActions post(String path, String body) throws Exception {
        return mvc.perform(
                MockMvcRequestBuilders.post(path)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body));
    }
}
