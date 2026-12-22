package uz.bytheway.identity.application;

import java.time.Instant;
import uz.bytheway.identity.domain.User;

public interface AccessTokenIssuer {

    AccessToken issue(User user);

    record AccessToken(String value, Instant expiresAt) {}
}
