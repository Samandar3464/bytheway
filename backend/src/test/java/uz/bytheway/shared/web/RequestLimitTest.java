package uz.bytheway.shared.web;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.Collections;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;

@IntegrationTest
class RequestLimitTest {

    private static final String LOGIN_REQUESTS = "/api/v1/auth/login-requests";
    private static final String RIDE_REQUESTS = "/api/v1/ride-requests";
    private static final String PLACE_NAMES = "/api/v1/place-names";
    private static final String INVALID = "{}";
    private static final Instant NOON = Instant.parse("2026-12-23T12:00:00Z");
    private static final RequestLimitProperties.Limit TWO_PER_HOUR =
            new RequestLimitProperties.Limit(2, Duration.ofHours(1));

    @Autowired ApiClient api;
    @Autowired JdbcClient jdbc;
    @Autowired RequestLimitProperties limits;

    @Test
    void limitsLoginAttemptsFromOneAddress() throws Exception {
        for (int attempt = 0; attempt < limits.login().count(); attempt++) {
            api.postFrom("203.0.113.7", LOGIN_REQUESTS, INVALID).andExpect(status().isBadRequest());
        }

        api.postFrom("203.0.113.7", LOGIN_REQUESTS, INVALID)
                .andExpect(status().isTooManyRequests())
                .andExpect(jsonPath("$.code").value("TOO_MANY_REQUESTS"));
        api.postFrom("203.0.113.8", LOGIN_REQUESTS, INVALID).andExpect(status().isBadRequest());
    }

    @Test
    void limitsListingsPerPerson() throws Exception {
        Session busy = api.loginNewUser();
        for (int attempt = 0; attempt < limits.listing().count(); attempt++) {
            api.post(busy, RIDE_REQUESTS, INVALID).andExpect(status().isBadRequest());
        }

        api.post(busy, RIDE_REQUESTS, INVALID).andExpect(status().isTooManyRequests());
        api.post(api.loginNewUser(), RIDE_REQUESTS, INVALID).andExpect(status().isBadRequest());
        api.get(busy, RIDE_REQUESTS).andExpect(status().isOk());
    }

    @Test
    void limitsHeavyRequestsPerPerson() throws Exception {
        Session busy = api.loginNewUser();
        String matches = "/api/v1/trips/" + UUID.randomUUID() + "/matches";
        for (int attempt = 0; attempt < limits.search().count(); attempt++) {
            api.get(busy, matches).andExpect(status().isNotFound());
        }
        for (int attempt = 0; attempt < limits.placeName().count(); attempt++) {
            api.post(busy, PLACE_NAMES, INVALID).andExpect(status().isBadRequest());
        }

        api.get(busy, matches).andExpect(status().isTooManyRequests());
        api.post(busy, PLACE_NAMES, INVALID).andExpect(status().isTooManyRequests());
        api.get(api.loginNewUser(), matches).andExpect(status().isNotFound());
    }

    @Test
    void limitsDriverApplications() throws Exception {
        Session applicant = api.loginNewUser();
        for (int attempt = 0; attempt < limits.document().count(); attempt++) {
            api.reviewDriver(api.applyAsDriver(applicant), "reject", "{\"reason\":\"Rasm xira\"}")
                    .andExpect(status().isOk());
        }

        api.sendDriverApplication(applicant).andExpect(status().isTooManyRequests());
    }

    @Test
    void countsParallelRequests() throws Exception {
        RequestCounter counter = counterAt(NOON);
        String caller = UUID.randomUUID().toString();
        Callable<Boolean> attempt =
                () -> counter.allows(RequestLimit.Action.OFFER, caller, TWO_PER_HOUR);

        try (var threads = Executors.newFixedThreadPool(8)) {
            long allowed = 0;
            for (var result : threads.invokeAll(Collections.nCopies(8, attempt))) {
                allowed += result.get() ? 1 : 0;
            }
            assertThat(allowed).isEqualTo(2);
        }
    }

    @Test
    void allowsAgainWhenTheWindowPasses() {
        String caller = UUID.randomUUID().toString();
        for (int used = 0; used < 3; used++) {
            counterAt(NOON).allows(RequestLimit.Action.OFFER, caller, TWO_PER_HOUR);
        }

        assertThat(allowedAt(NOON.plus(Duration.ofMinutes(59)), caller)).isFalse();
        assertThat(allowedAt(NOON.plus(Duration.ofMinutes(60)), caller)).isTrue();
    }

    private boolean allowedAt(Instant time, String caller) {
        return counterAt(time).allows(RequestLimit.Action.OFFER, caller, TWO_PER_HOUR);
    }

    private RequestCounter counterAt(Instant time) {
        return new RequestCounter(jdbc, Clock.fixed(time, ZoneOffset.UTC));
    }
}
