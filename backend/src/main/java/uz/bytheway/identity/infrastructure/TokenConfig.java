package uz.bytheway.identity.infrastructure;

import com.nimbusds.jose.jwk.source.ImmutableSecret;
import java.time.Clock;
import java.util.Base64;
import java.util.List;
import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.oauth2.core.DelegatingOAuth2TokenValidator;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwtClaimNames;
import org.springframework.security.oauth2.jwt.JwtClaimValidator;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import uz.bytheway.identity.application.AccessTokenIssuer;
import uz.bytheway.identity.application.AuthProperties;
import uz.bytheway.identity.application.TelegramTokenVerifier;

@Configuration
class TokenConfig {

    static final String TELEGRAM_ISSUER = "https://oauth.telegram.org";
    private static final String TELEGRAM_JWKS = TELEGRAM_ISSUER + "/.well-known/jwks.json";
    private static final int MIN_SECRET_BYTES = 32;

    @Bean
    TelegramTokenVerifier telegramTokenVerifier(AuthProperties properties, Clock clock) {
        NimbusJwtDecoder decoder = NimbusJwtDecoder.withJwkSetUri(TELEGRAM_JWKS).build();
        restrictToTelegram(decoder, properties.telegramClientId());
        return new TelegramJwtVerifier(decoder, properties.telegramTokenMaxAge(), clock);
    }

    static void restrictToTelegram(NimbusJwtDecoder decoder, String clientId) {
        JwtClaimValidator<List<String>> audience =
                new JwtClaimValidator<>(
                        JwtClaimNames.AUD, aud -> aud != null && aud.contains(clientId));
        decoder.setJwtValidator(
                new DelegatingOAuth2TokenValidator<>(
                        JwtValidators.createDefaultWithIssuer(TELEGRAM_ISSUER), audience));
    }

    @Bean
    AccessTokenIssuer accessTokenIssuer(AuthProperties properties, Clock clock) {
        NimbusJwtEncoder encoder =
                new NimbusJwtEncoder(new ImmutableSecret<>(secretKey(properties)));
        return new JwtAccessTokenIssuer(encoder, properties.accessTokenTtl(), clock);
    }

    /** Ilovaning o'z access tokenlarini tekshiradi, Telegram tokenlarini emas. */
    @Bean
    JwtDecoder accessTokenDecoder(AuthProperties properties) {
        NimbusJwtDecoder decoder =
                NimbusJwtDecoder.withSecretKey(secretKey(properties))
                        .macAlgorithm(MacAlgorithm.HS256)
                        .build();
        decoder.setJwtValidator(JwtValidators.createDefaultWithIssuer(JwtAccessTokenIssuer.ISSUER));
        return decoder;
    }

    private static SecretKey secretKey(AuthProperties properties) {
        byte[] secret = Base64.getDecoder().decode(properties.jwtSecret());
        if (secret.length < MIN_SECRET_BYTES) {
            throw new IllegalStateException("JWT_SECRET kamida 32 bayt bo'lishi kerak");
        }
        return new SecretKeySpec(secret, "HmacSHA256");
    }
}
