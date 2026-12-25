package uz.bytheway.identity.application;

import java.security.SecureRandom;
import java.time.Clock;
import java.time.Instant;
import java.util.Base64;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.identity.domain.RefreshToken;
import uz.bytheway.identity.domain.RefreshTokenRepository;
import uz.bytheway.identity.domain.User;
import uz.bytheway.identity.domain.UserRepository;
import uz.bytheway.shared.BusinessException;

@Service
public class SessionService {

    private static final int REFRESH_TOKEN_BYTES = 32;

    private final RefreshTokenRepository refreshTokens;
    private final UserRepository users;
    private final AccessTokenIssuer accessTokens;
    private final AuthProperties properties;
    private final Clock clock;
    private final SecureRandom random = new SecureRandom();

    SessionService(
            RefreshTokenRepository refreshTokens,
            UserRepository users,
            AccessTokenIssuer accessTokens,
            AuthProperties properties,
            Clock clock) {
        this.refreshTokens = refreshTokens;
        this.users = users;
        this.accessTokens = accessTokens;
        this.properties = properties;
        this.clock = clock;
    }

    @Transactional
    TokenPair open(User user) {
        return issuePair(user, UUID.randomUUID());
    }

    /**
     * Almashtirilgan token qisqa vaqt ichida qayta kelsa, telefon javobni ololmagan: internet
     * yo'lda uzilgan. U yangi token oladi, yetib bormagani esa bekor bo'ladi. Keyinroq kelsa, token
     * o'g'irlangan bo'lishi mumkin va butun oila yopiladi. Xato tashlanganda bu o'zgarish bazada
     * qolishi kerak, noRollbackFor shu uchun.
     */
    @Transactional(noRollbackFor = BusinessException.class)
    public TokenPair refresh(String rawToken) {
        Instant now = clock.instant();
        RefreshToken token =
                refreshTokens
                        .findAndLockByTokenHash(TokenHasher.sha256(rawToken))
                        .orElseThrow(SessionService::invalidToken);
        if (token.isRevoked()) {
            boolean wasOpen = refreshTokens.revokeFamily(token.familyId(), now) > 0;
            // Chiqilgan yoki bloklangan kirishda amaldagi token qolmaydi, u qayta ochilmaydi
            if (!wasOpen || !token.isRevokedWithin(properties.refreshRetryWindow(), now)) {
                throw invalidToken();
            }
        }
        if (token.isExpired(now)) {
            throw invalidToken();
        }
        User user = users.findById(token.userId()).orElseThrow(SessionService::invalidToken);
        user.requireActive();
        if (!token.isRevoked()) {
            token.revoke(now);
        }
        return issuePair(user, token.familyId());
    }

    @Transactional
    public void close(String rawToken) {
        refreshTokens
                .findAndLockByTokenHash(TokenHasher.sha256(rawToken))
                .ifPresent(token -> refreshTokens.revokeFamily(token.familyId(), clock.instant()));
    }

    private TokenPair issuePair(User user, UUID familyId) {
        String rawToken = randomToken();
        refreshTokens.save(
                RefreshToken.issue(
                        user.id(),
                        familyId,
                        TokenHasher.sha256(rawToken),
                        clock.instant().plus(properties.refreshTokenTtl())));
        AccessTokenIssuer.AccessToken accessToken = accessTokens.issue(user);
        return new TokenPair(accessToken.value(), accessToken.expiresAt(), rawToken);
    }

    private String randomToken() {
        byte[] bytes = new byte[REFRESH_TOKEN_BYTES];
        random.nextBytes(bytes);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
    }

    private static BusinessException invalidToken() {
        return new BusinessException(
                BusinessException.Kind.UNAUTHENTICATED,
                "REFRESH_TOKEN_INVALID",
                "Qaytadan kirish kerak");
    }
}
