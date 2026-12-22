package uz.bytheway.identity.infrastructure;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.regex.Pattern;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.security.oauth2.jwt.BadJwtException;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtException;
import uz.bytheway.identity.application.TelegramTokenVerifier;
import uz.bytheway.identity.domain.TelegramAccount;
import uz.bytheway.shared.BusinessException;

/** Imzo, iss, aud va exp'ni {@code decoder}, qolgan shartlarni shu sinf tekshiradi. */
class TelegramJwtVerifier implements TelegramTokenVerifier {

    private static final Logger log = LoggerFactory.getLogger(TelegramJwtVerifier.class);
    private static final Pattern PHONE = Pattern.compile("\\+[1-9]\\d{7,14}");
    private static final int MAX_NAME_LENGTH = 100;

    private final JwtDecoder decoder;
    private final Duration maxAge;
    private final Clock clock;

    TelegramJwtVerifier(JwtDecoder decoder, Duration maxAge, Clock clock) {
        this.decoder = decoder;
        this.maxAge = maxAge;
        this.clock = clock;
    }

    @Override
    public TelegramAccount verify(String idToken) {
        Jwt jwt = decode(idToken);
        Instant issuedAt = jwt.getIssuedAt();
        if (issuedAt == null || issuedAt.plus(maxAge).isBefore(clock.instant())) {
            throw invalidToken();
        }
        String subject = jwt.getSubject();
        if (subject == null || subject.isBlank()) {
            throw invalidToken();
        }
        return new TelegramAccount(
                subject, phoneOf(jwt), nameOf(jwt), jwt.getClaimAsString("picture"));
    }

    private Jwt decode(String idToken) {
        try {
            return decoder.decode(idToken);
        } catch (BadJwtException exception) {
            log.info("Telegram tokeni rad etildi: {}", exception.getMessage());
            throw invalidToken();
        } catch (JwtException exception) {
            log.error("Telegram kalitlarini olib bo'lmadi", exception);
            throw exception;
        }
    }

    private static String phoneOf(Jwt jwt) {
        String claim = jwt.getClaimAsString("phone_number");
        boolean rejected = Boolean.FALSE.equals(jwt.getClaimAsBoolean("phone_number_verified"));
        if (claim == null || rejected) {
            throw phoneRequired();
        }
        String phone = "+" + claim.replaceAll("\\D", "");
        if (!PHONE.matcher(phone).matches()) {
            throw phoneRequired();
        }
        return phone;
    }

    private static String nameOf(Jwt jwt) {
        String name = jwt.getClaimAsString("name");
        if (name == null || name.isBlank()) {
            return "Foydalanuvchi";
        }
        String trimmed = name.strip();
        return trimmed.length() <= MAX_NAME_LENGTH
                ? trimmed
                : trimmed.substring(0, MAX_NAME_LENGTH);
    }

    private static BusinessException invalidToken() {
        return new BusinessException(
                BusinessException.Kind.UNAUTHENTICATED,
                "TELEGRAM_TOKEN_INVALID",
                "Telegram tokeni yaroqsiz");
    }

    private static BusinessException phoneRequired() {
        return new BusinessException(
                BusinessException.Kind.INVALID,
                "PHONE_REQUIRED",
                "Telegram'da telefon raqamini ulashishga rozilik bering");
    }
}
