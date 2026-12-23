package uz.bytheway.feedback.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.Version;
import java.time.Instant;
import java.util.UUID;
import uz.bytheway.shared.BusinessException;

/** Kelishuvning bir tomoni ikkinchisi ustidan yozgan shikoyat. Uni administrator yopadi. */
@Entity
@Table(name = "complaints")
public class Complaint {

    public static final int MAX_COMMENT_LENGTH = 1000;

    @Id private UUID id;

    @Column(name = "booking_id")
    private UUID bookingId;

    @Column(name = "author_id")
    private UUID authorId;

    @Column(name = "accused_id")
    private UUID accusedId;

    @Enumerated(EnumType.STRING)
    private ComplaintReason reason;

    private String comment;

    @Enumerated(EnumType.STRING)
    private ComplaintStatus status;

    @Column(name = "created_at")
    private Instant createdAt;

    private String resolution;

    @Column(name = "resolved_by")
    private UUID resolvedBy;

    @Column(name = "resolved_at")
    private Instant resolvedAt;

    @Version private Long version;

    protected Complaint() {}

    public static Complaint file(
            UUID bookingId,
            UUID authorId,
            UUID accusedId,
            ComplaintReason reason,
            String comment,
            Instant now) {
        Complaint complaint = new Complaint();
        complaint.id = UUID.randomUUID();
        complaint.bookingId = bookingId;
        complaint.authorId = authorId;
        complaint.accusedId = accusedId;
        complaint.reason = reason;
        complaint.comment = comment == null || comment.isBlank() ? null : comment.strip();
        if (reason == ComplaintReason.OTHER && complaint.comment == null) {
            throw new BusinessException(
                    BusinessException.Kind.INVALID,
                    "COMPLAINT_COMMENT_REQUIRED",
                    "Nima bo'lganini yozing");
        }
        complaint.status = ComplaintStatus.OPEN;
        complaint.createdAt = now;
        return complaint;
    }

    public void resolve(UUID adminId, String decision, Instant now) {
        if (status == ComplaintStatus.RESOLVED) {
            throw new BusinessException(
                    BusinessException.Kind.CONFLICT,
                    "COMPLAINT_RESOLVED",
                    "Shikoyat allaqachon yopilgan");
        }
        status = ComplaintStatus.RESOLVED;
        resolution = decision.strip();
        resolvedBy = adminId;
        resolvedAt = now;
    }

    public UUID id() {
        return id;
    }

    public UUID bookingId() {
        return bookingId;
    }

    public UUID authorId() {
        return authorId;
    }

    public UUID accusedId() {
        return accusedId;
    }

    public ComplaintReason reason() {
        return reason;
    }

    public String comment() {
        return comment;
    }

    public ComplaintStatus status() {
        return status;
    }

    public Instant createdAt() {
        return createdAt;
    }

    public String resolution() {
        return resolution;
    }
}
