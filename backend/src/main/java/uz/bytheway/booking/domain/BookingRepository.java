package uz.bytheway.booking.domain;

import jakarta.persistence.LockModeType;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;

public interface BookingRepository extends JpaRepository<Booking, UUID> {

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
              and booking.status = uz.bytheway.booking.domain.BookingStatus.ACCEPTED
            order by booking.id
            """)
    List<Booking> lockAccepted(UUID tripId);

    @Query(
            """
            select booking from Booking booking
            where booking.driverId = :userId or booking.passengerId = :userId
            order by booking.createdAt desc, booking.id
            """)
    Page<Booking> findByParticipant(UUID userId, Pageable pageable);
}
