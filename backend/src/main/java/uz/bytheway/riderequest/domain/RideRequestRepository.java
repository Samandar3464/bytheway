package uz.bytheway.riderequest.domain;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

public interface RideRequestRepository extends JpaRepository<RideRequest, UUID> {

    Page<RideRequest> findByPassengerIdOrderByCreatedAtDescIdAsc(
            UUID passengerId, Pageable pageable);

    Optional<RideRequest> findByIdAndPassengerId(UUID id, UUID passengerId);

    @Modifying
    @Query(
            """
            update versioned RideRequest r
            set r.status = uz.bytheway.riderequest.domain.RideRequestStatus.EXPIRED
            where r.status = uz.bytheway.riderequest.domain.RideRequestStatus.OPEN
              and r.windowEnd <= :now
            """)
    int expireOverdue(Instant now);
}
