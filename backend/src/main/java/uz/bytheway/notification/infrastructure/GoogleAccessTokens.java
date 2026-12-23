package uz.bytheway.notification.infrastructure;

import com.fasterxml.jackson.annotation.JsonProperty;
import com.nimbusds.jose.JOSEException;
import com.nimbusds.jose.JWSAlgorithm;
import com.nimbusds.jose.JWSHeader;
import com.nimbusds.jose.JWSSigner;
import com.nimbusds.jose.crypto.RSASSASigner;
import com.nimbusds.jwt.JWTClaimsSet;
import com.nimbusds.jwt.SignedJWT;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Date;
import org.springframework.http.MediaType;
import org.springframework.util.LinkedMultiValueMap;
import org.springframework.util.MultiValueMap;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

/** Service account kaliti bilan qisqa muddatli Google tokenini oladi va eskirguncha saqlaydi. */
class GoogleAccessTokens {

    private static final String SCOPE = "https://www.googleapis.com/auth/firebase.messaging";
    private static final String GRANT_TYPE = "urn:ietf:params:oauth:grant-type:jwt-bearer";
    private static final Duration ASSERTION_LIFETIME = Duration.ofMinutes(10);

    /** Yo'lda eskirib qolmasligi uchun token muddatidan oldinroq yangilanadi. */
    private static final Duration RENEWAL_MARGIN = Duration.ofMinutes(5);

    private final RestClient http;
    private final ServiceAccount account;
    private final JWSSigner signer;
    private final Clock clock;

    private String token;
    private Instant renewAt = Instant.MIN;

    GoogleAccessTokens(RestClient http, ServiceAccount account, Clock clock) {
        this.http = http;
        this.account = account;
        this.signer = new RSASSASigner(account.privateKey());
        this.clock = clock;
    }

    synchronized String current() {
        Instant now = clock.instant();
        if (now.isBefore(renewAt)) {
            return token;
        }
        TokenResponse response = request(now);
        token = response.accessToken();
        renewAt = now.plusSeconds(response.expiresInSeconds()).minus(RENEWAL_MARGIN);
        return token;
    }

    private TokenResponse request(Instant now) {
        MultiValueMap<String, String> form = new LinkedMultiValueMap<>();
        form.add("grant_type", GRANT_TYPE);
        form.add("assertion", assertion(now));
        TokenResponse response =
                http.post()
                        .uri(account.tokenUri())
                        .contentType(MediaType.APPLICATION_FORM_URLENCODED)
                        .body(form)
                        .retrieve()
                        .body(TokenResponse.class);
        if (response == null || response.accessToken() == null) {
            throw new RestClientException("Google token bermadi");
        }
        return response;
    }

    private String assertion(Instant now) {
        JWTClaimsSet claims =
                new JWTClaimsSet.Builder()
                        .issuer(account.clientEmail())
                        .audience(account.tokenUri().toString())
                        .claim("scope", SCOPE)
                        .issueTime(Date.from(now))
                        .expirationTime(Date.from(now.plus(ASSERTION_LIFETIME)))
                        .build();
        SignedJWT jwt = new SignedJWT(new JWSHeader(JWSAlgorithm.RS256), claims);
        try {
            jwt.sign(signer);
        } catch (JOSEException exception) {
            throw new IllegalStateException("Google so'rovi imzolanmadi", exception);
        }
        return jwt.serialize();
    }

    private record TokenResponse(
            @JsonProperty("access_token") String accessToken,
            @JsonProperty("expires_in") long expiresInSeconds) {}
}
