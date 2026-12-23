package uz.bytheway.identity.application;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.identity.domain.LoginRequestRepository;
import uz.bytheway.identity.domain.RefreshTokenRepository;

@Component
class ExpiredTokenCleanup {

    /** Bir kunlik kodlar soni shu yozuvlardan hisoblanadi, shuning uchun ular darrov o'chmaydi. */
    private static final Duration LOGIN_REQUEST_RETENTION = Duration.ofDays(2);

    private final RefreshTokenRepository refreshTokens;
    private final LoginRequestRepository loginRequests;
    private final Clock clock;

    ExpiredTokenCleanup(
            RefreshTokenRepository refreshTokens,
            LoginRequestRepository loginRequests,
            Clock clock) {
        this.refreshTokens = refreshTokens;
        this.loginRequests = loginRequests;
        this.clock = clock;
    }

    @Scheduled(cron = "0 0 22 * * *", zone = "UTC")
    @Transactional
    public void deleteExpired() {
        Instant now = clock.instant();
        refreshTokens.deleteExpired(now);
        loginRequests.deleteCreatedBefore(now.minus(LOGIN_REQUEST_RETENTION));
    }
}
