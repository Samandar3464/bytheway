package uz.bytheway.identity.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.Version;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;

/**
 * Bazada faqat token xeshi turadi. Bitta kirishdan chiqqan tokenlar {@code familyId} bilan
 * bog'lanadi.
 */
@Entity
@Table(name = "refresh_tokens")
public class RefreshToken {

    @Id private UUID id;

    @Column(name = "user_id")
    private UUID userId;

    @Column(name = "family_id")
    private UUID familyId;

    @Column(name = "token_hash")
    private String tokenHash;

    @Column(name = "expires_at")
    private Instant expiresAt;

    @Column(name = "revoked_at")
    private Instant revokedAt;

    @Version private Long version;

    protected RefreshToken() {}

    public static RefreshToken issue(
            UUID userId, UUID familyId, String tokenHash, Instant expiresAt) {
        RefreshToken token = new RefreshToken();
        token.id = UUID.randomUUID();
        token.userId = userId;
        token.familyId = familyId;
        token.tokenHash = tokenHash;
        token.expiresAt = expiresAt;
        return token;
    }

    public void revoke(Instant now) {
        revokedAt = now;
    }

    public boolean isRevoked() {
        return revokedAt != null;
    }

    public boolean isRevokedWithin(Duration window, Instant now) {
        return isRevoked() && now.isBefore(revokedAt.plus(window));
    }

    public boolean isExpired(Instant now) {
        return !now.isBefore(expiresAt);
    }

    public UUID userId() {
        return userId;
    }

    public UUID familyId() {
        return familyId;
    }
}
