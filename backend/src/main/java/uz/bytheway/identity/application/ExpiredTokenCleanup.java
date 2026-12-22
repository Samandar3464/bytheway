package uz.bytheway.identity.application;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.identity.domain.RefreshTokenRepository;

@Component
class ExpiredTokenCleanup {

    /** Telegram tokeni bundan ancha oldin eskiradi, shuning uchun xeshini saqlash shart emas. */
    private static final Duration USED_TOKEN_RETENTION = Duration.ofDays(1);

    private final RefreshTokenRepository refreshTokens;
    private final UsedLoginTokens usedTokens;
    private final Clock clock;

    ExpiredTokenCleanup(
            RefreshTokenRepository refreshTokens, UsedLoginTokens usedTokens, Clock clock) {
        this.refreshTokens = refreshTokens;
        this.usedTokens = usedTokens;
        this.clock = clock;
    }

    @Scheduled(cron = "0 0 22 * * *", zone = "UTC")
    @Transactional
    public void deleteExpired() {
        Instant now = clock.instant();
        refreshTokens.deleteExpired(now);
        usedTokens.deleteUsedBefore(now.minus(USED_TOKEN_RETENTION));
    }
}
