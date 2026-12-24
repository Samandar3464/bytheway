package uz.bytheway.feedback.application;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Stream;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.booking.BookingApi;
import uz.bytheway.feedback.domain.Complaint;
import uz.bytheway.feedback.domain.ComplaintReason;
import uz.bytheway.feedback.domain.ComplaintRepository;
import uz.bytheway.feedback.domain.ComplaintStatus;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.shared.AdminActed;
import uz.bytheway.shared.AdminAction;
import uz.bytheway.shared.BusinessException;

/** Kelishgan tomonlarning shikoyatlari (F16). */
@Service
public class ComplaintService {

    private final ComplaintRepository complaints;
    private final BookingApi bookings;
    private final IdentityApi identity;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    ComplaintService(
            ComplaintRepository complaints,
            BookingApi bookings,
            IdentityApi identity,
            ApplicationEventPublisher events,
            Clock clock) {
        this.complaints = complaints;
        this.bookings = bookings;
        this.identity = identity;
        this.events = events;
        this.clock = clock;
    }

    /** Safar tugashi shart emas: muammo yo'lda yoki kutish paytida ham chiqadi. */
    @Transactional
    public void file(UUID authorId, UUID bookingId, ComplaintReason reason, String comment) {
        UUID accusedId = bookings.requireCounterpart(bookingId, authorId);
        if (complaints.existsByBookingIdAndAuthorId(bookingId, authorId)) {
            throw new BusinessException(
                    BusinessException.Kind.CONFLICT,
                    "ALREADY_COMPLAINED",
                    "Bu safar bo'yicha shikoyatingiz qabul qilingan");
        }
        complaints.save(
                Complaint.file(bookingId, authorId, accusedId, reason, comment, clock.instant()));
    }

    @Transactional(readOnly = true)
    public Page<ComplaintView> list(ComplaintStatus status, Pageable pageable) {
        return viewsOf(complaints.findByStatusOrderByCreatedAtAscIdAsc(status, pageable));
    }

    /** Shu odam ustidan yozilgan hamma shikoyat, ochiq va yopilgani ham. */
    @Transactional(readOnly = true)
    public Page<ComplaintView> listAgainst(UUID accusedId, Pageable pageable) {
        return viewsOf(complaints.findByAccusedIdOrderByCreatedAtDescIdAsc(accusedId, pageable));
    }

    private Page<ComplaintView> viewsOf(Page<Complaint> page) {
        List<UUID> userIds =
                page.stream()
                        .flatMap(found -> Stream.of(found.authorId(), found.accusedId()))
                        .distinct()
                        .toList();
        Map<UUID, UserSummary> users = identity.findUsers(userIds);
        return page.map(found ->
                ComplaintView.of(found, users.get(found.authorId()), users.get(found.accusedId())));
    }

    @Transactional
    public void resolve(UUID adminId, UUID complaintId, String resolution) {
        Complaint complaint =
                complaints
                        .findById(complaintId)
                        .orElseThrow(() ->
                                new BusinessException(
                                        BusinessException.Kind.NOT_FOUND,
                                        "COMPLAINT_NOT_FOUND",
                                        "Shikoyat topilmadi"));
        complaint.resolve(adminId, resolution, clock.instant());
        events.publishEvent(
                new AdminActed(
                        adminId,
                        AdminAction.COMPLAINT_RESOLVED,
                        complaintId,
                        complaint.accusedId(),
                        resolution));
    }

    public record ComplaintView(
            UUID id,
            UUID bookingId,
            ComplaintReason reason,
            String comment,
            ComplaintStatus status,
            Instant createdAt,
            String resolution,
            UserSummary author,
            UserSummary accused) {

        static ComplaintView of(Complaint complaint, UserSummary author, UserSummary accused) {
            return new ComplaintView(
                    complaint.id(),
                    complaint.bookingId(),
                    complaint.reason(),
                    complaint.comment(),
                    complaint.status(),
                    complaint.createdAt(),
                    complaint.resolution(),
                    author,
                    accused);
        }
    }
}
