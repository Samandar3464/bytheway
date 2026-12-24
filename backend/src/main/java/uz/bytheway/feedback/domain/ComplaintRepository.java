package uz.bytheway.feedback.domain;

import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ComplaintRepository extends JpaRepository<Complaint, UUID> {

    boolean existsByBookingIdAndAuthorId(UUID bookingId, UUID authorId);

    Page<Complaint> findByAccusedIdOrderByCreatedAtDescIdAsc(UUID accusedId, Pageable pageable);

    Page<Complaint> findByStatusOrderByCreatedAtAscIdAsc(ComplaintStatus status, Pageable pageable);
}
