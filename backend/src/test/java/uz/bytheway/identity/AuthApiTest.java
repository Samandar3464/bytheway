package uz.bytheway.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.IntegrationTest;

@IntegrationTest
class AuthApiTest {

    @Autowired MockMvc mvc;
    @Autowired ApiClient api;
    @Autowired JdbcClient jdbc;

    @Test
    void createsUserOnFirstLoginAndReusesItLater() throws Exception {
        String subject = UUID.randomUUID().toString();

        String first = profileId(api.login(subject, "+998901234567"));
        String second = profileId(api.login(subject, "+998907654321"));

        assertThat(second).isEqualTo(first);
        me(api.login(subject, "+998907654321"))
                .andExpect(jsonPath("$.phone").value("+998907654321"))
                .andExpect(jsonPath("$.role").value("USER"));
    }

    @Test
    void keepsAdminDataClosedToVisitors() throws Exception {
        mvc.perform(get("/api/v1/admin/users")).andExpect(status().isUnauthorized());
    }

    @Test
    void rejectsBlockedUserOnLoginAndRefresh() throws Exception {
        String subject = UUID.randomUUID().toString();
        ApiClient.Session session = api.login(subject, "+998901234567");
        jdbc.sql("update users set status = 'BLOCKED' where telegram_subject = ?")
                .param(subject)
                .update();

        api.confirmLogin(subject, "+998901234567")
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("USER_BLOCKED"));
        refresh(session.refreshToken()).andExpect(status().isForbidden());
    }

    @Test
    void closesFamilyWhenOldRefreshTokenIsReusedLater() throws Exception {
        String original = api.loginNewUser().refreshToken();
        String rotated = refreshTokenFrom(refresh(original).andExpect(status().isOk()));
        jdbc.sql(
                        "update refresh_tokens set revoked_at = revoked_at - interval '11 minutes'"
                                + " where token_hash = encode(sha256(convert_to(?, 'UTF8')), 'hex')")
                .param(original)
                .update();

        refresh(original).andExpect(status().isUnauthorized());

        refresh(rotated)
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value("REFRESH_TOKEN_INVALID"));
    }

    @Test
    void renewsAgainWhenTheAnswerWasLost() throws Exception {
        String original = api.loginNewUser().refreshToken();
        refresh(original).andExpect(status().isOk());

        String received = refreshTokenFrom(refresh(original).andExpect(status().isOk()));

        refresh(received).andExpect(status().isOk());
    }

    @Test
    void parallelRefreshLeavesOneValidToken() throws Exception {
        String token = api.loginNewUser().refreshToken();
        Callable<Integer> attempt = () -> refresh(token).andReturn().getResponse().getStatus();

        try (var executor = Executors.newFixedThreadPool(4)) {
            assertThat(executor.invokeAll(List.of(attempt, attempt, attempt, attempt)))
                    .allSatisfy(future -> assertThat(future.resultNow()).isEqualTo(200));
        }

        assertThat(
                        jdbc.sql(
                                        """
                                        select count(*) from refresh_tokens
                                        where revoked_at is null and family_id =
                                            (select family_id from refresh_tokens
                                             where token_hash = encode(sha256(convert_to(?, 'UTF8')), 'hex'))
                                        """)
                                .param(token)
                                .query(Long.class)
                                .single())
                .isEqualTo(1);
    }

    @Test
    void replacedTokenDoesNotReopenClosedSession() throws Exception {
        String original = api.loginNewUser().refreshToken();
        String rotated = refreshTokenFrom(refresh(original).andExpect(status().isOk()));
        mvc.perform(json(post("/api/v1/auth/logout"), refreshBody(rotated)))
                .andExpect(status().isNoContent());

        refresh(original).andExpect(status().isUnauthorized());
    }

    @Test
    void logoutInvalidatesRefreshToken() throws Exception {
        String token = api.loginNewUser().refreshToken();

        mvc.perform(json(post("/api/v1/auth/logout"), refreshBody(token)))
                .andExpect(status().isNoContent());

        refresh(token).andExpect(status().isUnauthorized());
    }

    @Test
    void updatesProfileAndKeepsNameAfterNextLogin() throws Exception {
        String subject = UUID.randomUUID().toString();
        ApiClient.Session session = api.login(subject, "+998901234567");

        mvc.perform(
                        json(
                                        put("/api/v1/me"),
                                        """
                                        {"firstName":" Vali ","lastName":" Aliyev ","birthDate":"1998-03-15",
                                         "language":"RU"}\
                                        """)
                                .header(HttpHeaders.AUTHORIZATION, session.authorization()))
                .andExpect(status().isOk());

        me(api.login(subject, "+998901234567"))
                .andExpect(jsonPath("$.firstName").value("Vali"))
                .andExpect(jsonPath("$.lastName").value("Aliyev"))
                .andExpect(jsonPath("$.birthDate").value("1998-03-15"))
                .andExpect(jsonPath("$.language").value("RU"));
    }

    @Test
    void reportsInvalidProfileFields() throws Exception {
        mvc.perform(
                        json(
                                        put("/api/v1/me"),
                                        """
                                        {"firstName":" ","birthDate":"2999-01-01","language":"UZ"}\
                                        """)
                                .header(
                                        HttpHeaders.AUTHORIZATION,
                                        api.loginNewUser().authorization()))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("VALIDATION_FAILED"))
                .andExpect(jsonPath("$.fields.firstName").exists())
                .andExpect(jsonPath("$.fields.lastName").exists())
                .andExpect(jsonPath("$.fields.birthDate").exists());
    }

    @Test
    void newPersonHasNoDetailsUntilRegistered() throws Exception {
        me(api.loginNewUser())
                .andExpect(jsonPath("$.lastName").isEmpty())
                .andExpect(jsonPath("$.birthDate").isEmpty());
    }

    @Test
    void requiresTokenForProfile() throws Exception {
        mvc.perform(get("/api/v1/me"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.code").value("UNAUTHENTICATED"));
        mvc.perform(get("/api/v1/me").header(HttpHeaders.AUTHORIZATION, "Bearer soxta"))
                .andExpect(status().isUnauthorized());
    }

    private ResultActions me(ApiClient.Session session) throws Exception {
        return mvc.perform(
                        get("/api/v1/me")
                                .header(HttpHeaders.AUTHORIZATION, session.authorization()))
                .andExpect(status().isOk());
    }

    private String profileId(ApiClient.Session session) throws Exception {
        return JsonPath.read(me(session).andReturn().getResponse().getContentAsString(), "$.id");
    }

    private ResultActions refresh(String token) throws Exception {
        return mvc.perform(json(post("/api/v1/auth/refresh"), refreshBody(token)));
    }

    private static String refreshBody(String token) {
        return "{\"refreshToken\":\"%s\"}".formatted(token);
    }

    private static String refreshTokenFrom(ResultActions result) throws Exception {
        return JsonPath.read(
                result.andReturn().getResponse().getContentAsString(), "$.refreshToken");
    }

    private static org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder json(
            org.springframework.test.web.servlet.request.MockHttpServletRequestBuilder request,
            String body) {
        return request.contentType(MediaType.APPLICATION_JSON).content(body);
    }
}
