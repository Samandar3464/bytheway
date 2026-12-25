package uz.bytheway.riderequest.domain;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.JpaSpecificationExecutor;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import uz.bytheway.shared.DayCount;

public interface RideRequestRepository
        extends JpaRepository<RideRequest, UUID>, JpaSpecificationExecutor<RideRequest> {

    Page<RideRequest> findByPassengerIdOrderByCreatedAtDescIdAsc(
            UUID passengerId, Pageable pageable);

    Optional<RideRequest> findByIdAndPassengerId(UUID id, UUID passengerId);

    /** Safar qulflangandan keyin qulflanadi, tartib hamma joyda bir xil. */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select request from RideRequest request where request.id = :id")
    Optional<RideRequest> lock(UUID id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query(
            """
            select request from RideRequest request
            where request.passengerId = :passengerId
              and request.status = uz.bytheway.riderequest.domain.RideRequestStatus.OPEN
              and request.windowEnd > :now
            order by request.id
            """)
    List<RideRequest> lockOpen(UUID passengerId, Instant now);

    @Modifying
    @Query(
            """
            update versioned RideRequest r
            set r.status = uz.bytheway.riderequest.domain.RideRequestStatus.EXPIRED
            where r.status = uz.bytheway.riderequest.domain.RideRequestStatus.OPEN
              and r.windowEnd <= :now
            """)
    int expireOverdue(Instant now);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query(
            """
            select request from RideRequest request
            where request.status = uz.bytheway.riderequest.domain.RideRequestStatus.OPEN
              and request.expiryReminded = false
              and request.windowEnd > :now
              and request.windowEnd <= :until
            order by request.id
            """)
    List<RideRequest> lockExpiring(Instant now, Instant until);

    @Modifying
    @Query(
            """
            update versioned RideRequest r
            set r.status = uz.bytheway.riderequest.domain.RideRequestStatus.CANCELLED
            where r.status = uz.bytheway.riderequest.domain.RideRequestStatus.EXPIRED
              and r.windowEnd <= :hiddenSince
            """)
    int cancelAbandoned(Instant hiddenSince);

    @Query(
            value =
                    """
                    select cast(created_at at time zone :zone as date) as day, count(*) as total
                    from ride_requests
                    where created_at >= :since
                    group by 1
                    """,
            nativeQuery = true)
    List<DayCount> countByDay(String zone, Instant since);
}
