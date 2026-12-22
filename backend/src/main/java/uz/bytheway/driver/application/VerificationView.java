package uz.bytheway.driver.application;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.driver.domain.DriverProfile;
import uz.bytheway.driver.domain.VehicleDetails;
import uz.bytheway.driver.domain.VerificationStatus;

public record VerificationView(
        UUID id,
        VerificationStatus status,
        VehicleDetails vehicle,
        Instant submittedAt,
        String rejectionReason) {

    static VerificationView from(DriverProfile profile) {
        return new VerificationView(
                profile.id(),
                profile.status(),
                profile.vehicle(),
                profile.submittedAt(),
                profile.rejectionReason());
    }
}
