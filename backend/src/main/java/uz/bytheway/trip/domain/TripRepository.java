package uz.bytheway.trip.domain;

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
import org.springframework.data.jpa.repository.Query;
import uz.bytheway.shared.DayCount;

public interface TripRepository extends JpaRepository<Trip, UUID>, JpaSpecificationExecutor<Trip> {

    Page<Trip> findByDriverIdOrderByDepartAtDescIdAsc(UUID driverId, Pageable pageable);

    Optional<Trip> findByIdAndDriverId(UUID id, UUID driverId);

    boolean existsByDriverIdAndStatusAndIdNot(UUID driverId, TripStatus status, UUID id);

    /** Kelishuv va bekor qilish bir-birini kutishi uchun safar har doim birinchi qulflanadi. */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select trip from Trip trip where trip.id = :id")
    Optional<Trip> lock(UUID id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query(
            """
            select trip from Trip trip
            where trip.driverId = :driverId
              and trip.status in (
                  uz.bytheway.trip.domain.TripStatus.PLANNED,
                  uz.bytheway.trip.domain.TripStatus.ACTIVE)
            order by trip.id
            """)
    List<Trip> lockOpen(UUID driverId);

    @Query(
            value =
                    """
                    select cast(created_at at time zone :zone as date) as day, count(*) as total
                    from trips
                    where created_at >= :since
                    group by 1
                    """,
            nativeQuery = true)
    List<DayCount> countByDay(String zone, Instant since);
}
