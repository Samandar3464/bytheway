package uz.bytheway.driver.application;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.driver.DriverReviewed;
import uz.bytheway.driver.DriverRevoked;
import uz.bytheway.driver.domain.DocumentType;
import uz.bytheway.driver.domain.DriverProfile;
import uz.bytheway.driver.domain.DriverProfileRepository;
import uz.bytheway.driver.domain.VerificationStatus;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.shared.AdminActed;
import uz.bytheway.shared.AdminAction;

/** Administratorning arizalarni ko'rib chiqishi. */
@Service
public class VerificationReviewService {

    private final DriverProfileRepository profiles;
    private final DocumentStorage storage;
    private final IdentityApi identity;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    VerificationReviewService(
            DriverProfileRepository profiles,
            DocumentStorage storage,
            IdentityApi identity,
            ApplicationEventPublisher events,
            Clock clock) {
        this.profiles = profiles;
        this.storage = storage;
        this.identity = identity;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public Page<ReviewItem> list(VerificationStatus status, Pageable pageable) {
        Page<DriverProfile> page =
                profiles.findByStatusOrderBySubmittedAtAscIdAsc(status, pageable);
        List<UUID> userIds = page.map(DriverProfile::userId).getContent();
        Map<UUID, UserSummary> users = identity.findUsers(userIds);
        return page.map(profile ->
                new ReviewItem(VerificationView.from(profile), users.get(profile.userId())));
    }

    @Transactional(readOnly = true)
    public Optional<ReviewItem> findOfUser(UUID userId) {
        return profiles.findByUserId(userId)
                .map(profile ->
                        new ReviewItem(
                                VerificationView.from(profile),
                                identity.findUsers(List.of(userId)).get(userId)));
    }

    @Transactional
    public VerificationView approve(UUID verificationId, UUID adminId) {
        DriverProfile profile = find(verificationId);
        profile.approve(adminId, clock.instant());
        record(adminId, AdminAction.DRIVER_APPROVED, profile, null);
        return announce(profile);
    }

    @Transactional
    public VerificationView reject(UUID verificationId, UUID adminId, String reason) {
        DriverProfile profile = find(verificationId);
        profile.reject(adminId, reason, clock.instant());
        record(adminId, AdminAction.DRIVER_REJECTED, profile, reason);
        return announce(profile);
    }

    @Transactional
    public VerificationView revoke(UUID verificationId, UUID adminId, String reason) {
        DriverProfile profile = find(verificationId);
        profile.revoke(adminId, reason, clock.instant());
        record(adminId, AdminAction.DRIVER_REVOKED, profile, reason);
        events.publishEvent(new DriverRevoked(profile.userId()));
        return VerificationView.from(profile);
    }

    private void record(UUID adminId, AdminAction action, DriverProfile profile, String reason) {
        events.publishEvent(
                new AdminActed(adminId, action, profile.id(), profile.userId(), reason));
    }

    private VerificationView announce(DriverProfile profile) {
        events.publishEvent(new DriverReviewed(profile.userId()));
        return VerificationView.from(profile);
    }

    public byte[] document(UUID verificationId, DocumentType type) {
        var keys = find(verificationId).documents();
        return storage.load(
                switch (type) {
                    case DRIVER_LICENSE -> keys.driverLicense();
                    case VEHICLE_REGISTRATION -> keys.vehicleRegistration();
                });
    }

    private DriverProfile find(UUID verificationId) {
        return profiles.findById(verificationId).orElseThrow(DriverErrors::verificationNotFound);
    }

    public record ReviewItem(VerificationView verification, UserSummary driver) {}
}
