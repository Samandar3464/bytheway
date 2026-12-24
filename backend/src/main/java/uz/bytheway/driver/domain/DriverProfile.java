package uz.bytheway.driver.domain;

import jakarta.persistence.CascadeType;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;
import jakarta.persistence.Version;
import java.time.Instant;
import java.util.UUID;
import uz.bytheway.shared.BusinessException;

/**
 * Haydovchi arizasi. Holat PENDING dan APPROVED yoki REJECTED ga, APPROVED dan REJECTED ga (ruxsat
 * qaytarib olinganda), REJECTED dan PENDING ga o'tadi.
 */
@Entity
@Table(name = "driver_profiles")
public class DriverProfile {

    @Id private UUID id;

    @Column(name = "user_id")
    private UUID userId;

    @Enumerated(EnumType.STRING)
    private VerificationStatus status;

    @OneToOne(cascade = CascadeType.ALL, fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "vehicle_id")
    private Vehicle vehicle;

    @Column(name = "license_file")
    private String licenseFile;

    @Column(name = "registration_file")
    private String registrationFile;

    @Column(name = "submitted_at")
    private Instant submittedAt;

    @Column(name = "reviewed_at")
    private Instant reviewedAt;

    @Column(name = "reviewed_by")
    private UUID reviewedBy;

    @Column(name = "rejection_reason")
    private String rejectionReason;

    @Version private Long version;

    protected DriverProfile() {}

    public static DriverProfile submit(
            UUID userId, VehicleDetails vehicle, DocumentKeys documents, Instant now) {
        DriverProfile profile = new DriverProfile();
        profile.id = UUID.randomUUID();
        profile.userId = userId;
        profile.vehicle = new Vehicle(vehicle);
        profile.startReview(documents, now);
        return profile;
    }

    public void resubmit(VehicleDetails newVehicle, DocumentKeys documents, Instant now) {
        requireCanResubmit();
        vehicle.change(newVehicle);
        startReview(documents, now);
    }

    public void requireCanResubmit() {
        if (status != VerificationStatus.REJECTED) {
            throw conflict("VERIFICATION_ALREADY_SUBMITTED", "Ariza allaqachon yuborilgan");
        }
    }

    public void approve(UUID adminId, Instant now) {
        review(VerificationStatus.APPROVED, adminId, now);
    }

    public void reject(UUID adminId, String reason, Instant now) {
        review(VerificationStatus.REJECTED, adminId, now);
        rejectionReason = reason.strip();
    }

    /** Tasdiqlangan haydovchi ruxsatini yo'qotadi, hujjatlarini yangilab qayta ariza beradi. */
    public void revoke(UUID adminId, String reason, Instant now) {
        if (status != VerificationStatus.APPROVED) {
            throw conflict("DRIVER_NOT_APPROVED", "Bu haydovchining ruxsati yo'q");
        }
        decide(VerificationStatus.REJECTED, adminId, now);
        rejectionReason = reason.strip();
    }

    private void review(VerificationStatus decision, UUID adminId, Instant now) {
        if (status != VerificationStatus.PENDING) {
            throw conflict("VERIFICATION_ALREADY_REVIEWED", "Ariza allaqachon ko'rib chiqilgan");
        }
        decide(decision, adminId, now);
    }

    private void decide(VerificationStatus decision, UUID adminId, Instant now) {
        status = decision;
        reviewedBy = adminId;
        reviewedAt = now;
    }

    private void startReview(DocumentKeys documents, Instant now) {
        status = VerificationStatus.PENDING;
        licenseFile = documents.driverLicense();
        registrationFile = documents.vehicleRegistration();
        submittedAt = now;
        reviewedAt = null;
        reviewedBy = null;
        rejectionReason = null;
    }

    private static BusinessException conflict(String code, String message) {
        return new BusinessException(BusinessException.Kind.CONFLICT, code, message);
    }

    public UUID id() {
        return id;
    }

    public UUID userId() {
        return userId;
    }

    public VerificationStatus status() {
        return status;
    }

    public UUID vehicleId() {
        return vehicle.id();
    }

    public VehicleDetails vehicle() {
        return vehicle.details();
    }

    public DocumentKeys documents() {
        return new DocumentKeys(licenseFile, registrationFile);
    }

    public Instant submittedAt() {
        return submittedAt;
    }

    public String rejectionReason() {
        return rejectionReason;
    }
}
