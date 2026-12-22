package uz.bytheway.identity.infrastructure;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import org.springframework.security.oauth2.jose.jws.MacAlgorithm;
import org.springframework.security.oauth2.jwt.JwsHeader;
import org.springframework.security.oauth2.jwt.JwtClaimsSet;
import org.springframework.security.oauth2.jwt.JwtEncoder;
import org.springframework.security.oauth2.jwt.JwtEncoderParameters;
import uz.bytheway.identity.application.AccessTokenIssuer;
import uz.bytheway.identity.domain.User;

class JwtAccessTokenIssuer implements AccessTokenIssuer {

    static final String ISSUER = "bytheway";
    static final String ROLE_CLAIM = "role";

    private final JwtEncoder encoder;
    private final Duration ttl;
    private final Clock clock;

    JwtAccessTokenIssuer(JwtEncoder encoder, Duration ttl, Clock clock) {
        this.encoder = encoder;
        this.ttl = ttl;
        this.clock = clock;
    }

    @Override
    public AccessToken issue(User user) {
        Instant now = clock.instant();
        Instant expiresAt = now.plus(ttl);
        JwtClaimsSet claims =
                JwtClaimsSet.builder()
                        .issuer(ISSUER)
                        .subject(user.id().toString())
                        .issuedAt(now)
                        .expiresAt(expiresAt)
                        .claim(ROLE_CLAIM, user.role().name())
                        .build();
        JwsHeader header = JwsHeader.with(MacAlgorithm.HS256).build();
        String value = encoder.encode(JwtEncoderParameters.from(header, claims)).getTokenValue();
        return new AccessToken(value, expiresAt);
    }
}
