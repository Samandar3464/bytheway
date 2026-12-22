package uz.bytheway.identity.infrastructure;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.crypto.RSASSASigner;
import com.nimbusds.jose.jwk.RSAKey;
import com.nimbusds.jose.jwk.gen.RSAKeyGenerator;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Date;
import java.util.function.UnaryOperator;
import org.junit.jupiter.api.BeforeAll;
import org.junit.jupiter.api.Test;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import uz.bytheway.identity.domain.TelegramAccount;
import uz.bytheway.shared.BusinessException;

class TelegramJwtVerifierTest {

    private static final String CLIENT_ID = "12345";
    private static RSAKey telegramKey;
    private static TelegramJwtVerifier verifier;

    @BeforeAll
    static void createVerifier() throws Exception {
        telegramKey = new RSAKeyGenerator(2048).generate();
        NimbusJwtDecoder decoder =
                NimbusJwtDecoder.withPublicKey(telegramKey.toRSAPublicKey()).build();
        TokenConfig.restrictToTelegram(decoder, CLIENT_ID);
        verifier = new TelegramJwtVerifier(decoder, Duration.ofMinutes(5), Clock.systemUTC());
    }

    @Test
    void readsAccountFromValidToken() throws Exception {
        TelegramAccount account = verifier.verify(token(telegramKey, claims -> claims));

        assertThat(account)
                .isEqualTo(new TelegramAccount("777", "+998901234567", "Ali Valiyev", null));
    }

    @Test
    void rejectsTokenSignedByAnotherKey() throws Exception {
        assertRejected(
                token(new RSAKeyGenerator(2048).generate(), claims -> claims),
                "TELEGRAM_TOKEN_INVALID");
    }

    @Test
    void rejectsTokenIssuedForAnotherBot() throws Exception {
        assertRejected(
                token(telegramKey, claims -> claims.audience("999")), "TELEGRAM_TOKEN_INVALID");
    }

    @Test
    void rejectsTokenFromAnotherIssuer() throws Exception {
        assertRejected(
                token(telegramKey, claims -> claims.issuer("https://evil.example")),
                "TELEGRAM_TOKEN_INVALID");
    }

    @Test
    void rejectsExpiredToken() throws Exception {
        assertRejected(
                token(telegramKey, claims -> claims.expirationTime(minutesFromNow(-3))),
                "TELEGRAM_TOKEN_INVALID");
    }

    @Test
    void rejectsTokenIssuedLongAgo() throws Exception {
        assertRejected(
                token(telegramKey, claims -> claims.issueTime(minutesFromNow(-6))),
                "TELEGRAM_TOKEN_INVALID");
    }

    @Test
    void rejectsTokenWithoutPhone() throws Exception {
        assertRejected(
                token(telegramKey, claims -> claims.claim("phone_number", null)), "PHONE_REQUIRED");
    }

    @Test
    void rejectsUnverifiedPhone() throws Exception {
        assertRejected(
                token(telegramKey, claims -> claims.claim("phone_number_verified", false)),
                "PHONE_REQUIRED");
    }

    private static void assertRejected(String token, String code) {
        assertThatThrownBy(() -> verifier.verify(token))
                .isInstanceOfSatisfying(
                        BusinessException.class,
                        exception -> assertThat(exception.code()).isEqualTo(code));
    }

    private static String token(RSAKey key, UnaryOperator<JWTClaimsSet.Builder> change)
            throws Exception {
        JWTClaimsSet.Builder claims =
                new JWTClaimsSet.Builder()
                        .issuer(TokenConfig.TELEGRAM_ISSUER)
                        .audience(CLIENT_ID)
                        .subject("777")
                        .issueTime(minutesFromNow(0))
                        .expirationTime(minutesFromNow(60))
                        .claim("name", "Ali Valiyev")
                        .claim("phone_number", "998901234567")
                        .claim("phone_number_verified", true);
        SignedJWT jwt =
                new SignedJWT(new JWSHeader(JWSAlgorithm.RS256), change.apply(claims).build());
        jwt.sign(new RSASSASigner(key));
        return jwt.serialize();
    }

    private static Date minutesFromNow(int minutes) {
        return Date.from(Instant.now().plus(Duration.ofMinutes(minutes)));
    }
}
