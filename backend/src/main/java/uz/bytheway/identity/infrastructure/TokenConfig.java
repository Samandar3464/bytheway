package uz.bytheway.identity.infrastructure;

import com.nimbusds.jose.jwk.source.ImmutableSecret;
import java.time.Clock;
import java.util.Base64;
import javax.crypto.SecretKey;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwtDecoder;
import org.springframework.security.oauth2.jwt.JwtValidators;
import org.springframework.security.oauth2.jwt.NimbusJwtDecoder;
import org.springframework.security.oauth2.jwt.NimbusJwtEncoder;
import uz.bytheway.identity.application.AccessTokenIssuer;
import uz.bytheway.identity.application.AuthProperties;

@Configuration
class TokenConfig {

    private static final int MIN_SECRET_BYTES = 32;

    @Bean
    AccessTokenIssuer accessTokenIssuer(AuthProperties properties, Clock clock) {
        NimbusJwtEncoder encoder =
                new NimbusJwtEncoder(new ImmutableSecret<>(secretKey(properties)));
        return new JwtAccessTokenIssuer(encoder, properties.accessTokenTtl(), clock);
    }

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
