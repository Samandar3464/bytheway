package uz.bytheway.riderequest.domain;

import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface SavedRequestRepository extends JpaRepository<SavedRequest, UUID> {

    Page<SavedRequest> findByPassengerIdOrderByCreatedAtDescIdAsc(
            UUID passengerId, Pageable pageable);

    /**
     * @return o'chirilgan yozuvlar soni
     */
    long deleteByIdAndPassengerId(UUID id, UUID passengerId);
}
