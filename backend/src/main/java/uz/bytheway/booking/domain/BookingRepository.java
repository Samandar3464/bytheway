package uz.bytheway.booking.domain;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.Collection;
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

public interface BookingRepository
        extends JpaRepository<Booking, UUID>, JpaSpecificationExecutor<Booking> {

    Optional<Booking> findByOfferId(UUID offerId);

    List<Booking> findByTripIdInAndStatusIn(
            Collection<UUID> tripIds, Collection<BookingStatus> statuses);

    /** Ikki tomon bir vaqtda bekor qilsa yoki safar yopilsa, ular bir-birini kutadi. */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select booking from Booking booking where booking.id = :id")
    Optional<Booking> lock(UUID id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query(
            """
            select booking from Booking booking
            where booking.tripId = :tripId
              and booking.status = :status
            order by booking.id
            """)
    List<Booking> lockByTrip(UUID tripId, BookingStatus status);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query(
            """
            select booking from Booking booking
            where booking.passengerId = :passengerId
              and booking.status = uz.bytheway.booking.domain.BookingStatus.ACCEPTED
            order by booking.id
            """)
    List<Booking> lockAwaited(UUID passengerId);

    @Query(
            """
            select booking.tripId from Booking booking
            where booking.id = :id and booking.driverId = :driverId
            """)
    Optional<UUID> findTripId(UUID id, UUID driverId);

    boolean existsByTripIdAndStatus(UUID tripId, BookingStatus status);

    @Query(
            """
            select count(booking) from Booking booking
            where booking.tripId = :tripId
              and booking.status in (
                  uz.bytheway.booking.domain.BookingStatus.ACCEPTED,
                  uz.bytheway.booking.domain.BookingStatus.PICKED_UP)
            """)
    long countUnfinished(UUID tripId);

    @Query(
            """
            select booking from Booking booking
            where booking.driverId = :userId or booking.passengerId = :userId
            order by booking.createdAt desc, booking.id
            """)
    Page<Booking> findByParticipant(UUID userId, Pageable pageable);

    @Query(
            value =
                    """
                    select cast(created_at at time zone :zone as date) as day, count(*) as total
                    from bookings
                    where created_at >= :since
                    group by 1
                    """,
            nativeQuery = true)
    List<DayCount> countByDay(String zone, Instant since);
}
