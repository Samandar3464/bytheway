package uz.bytheway.offer.domain;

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

public interface OfferRepository
        extends JpaRepository<Offer, UUID>, JpaSpecificationExecutor<Offer> {

    /**
     * Qulfdan oldin faqat shu ikki ID o'qiladi. Taklifning o'zi oldindan yuklansa, qulfdan keyin
     * ham eski holati ko'rinib qoladi.
     */
    @Query(
            """
            select new uz.bytheway.offer.domain.OfferTarget(offer.tripId, offer.rideRequestId)
            from Offer offer where offer.id = :id
            """)
    Optional<OfferTarget> findTarget(UUID id);

    @Query(
            """
            select count(offer) > 0 from Offer offer
            where offer.id = :id
              and offer.status = uz.bytheway.offer.domain.OfferStatus.ACCEPTED
            """)
    boolean isAccepted(UUID id);

    /**
     * Kelishuv yopishi mumkin bo'lgan takliflar: shu safarniki, shu e'lonniki va yo'lovchining
     * boshqa haydovchilarga o'zi yuborganlari. ID tartibi parallel tranzaksiyalar bir-birini o'zaro
     * kutib qolmasligi uchun kerak.
     */
    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query(
            """
            select offer from Offer offer
            where offer.status = uz.bytheway.offer.domain.OfferStatus.PENDING
              and (offer.tripId = :tripId
                   or offer.rideRequestId = :requestId
                   or (offer.passengerId = :passengerId
                       and offer.proposedBy = uz.bytheway.offer.domain.Side.PASSENGER))
            order by offer.id
            """)
    List<Offer> lockPending(UUID tripId, UUID requestId, UUID passengerId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select offer from Offer offer where offer.id = :id")
    Optional<Offer> lock(UUID id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    List<Offer> findByTripIdAndStatusOrderById(UUID tripId, OfferStatus status);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    List<Offer> findByRideRequestIdAndStatusOrderById(UUID requestId, OfferStatus status);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<Offer> findByTripIdAndRideRequestIdAndStatus(
            UUID tripId, UUID requestId, OfferStatus status);

    @Query(
            """
            select offer from Offer offer
            where offer.driverId = :userId or offer.passengerId = :userId
            order by offer.createdAt desc, offer.id
            """)
    Page<Offer> findByParticipant(UUID userId, Pageable pageable);

    Page<Offer> findByPassengerIdAndRideRequestIdOrderByCreatedAtDescIdAsc(
            UUID passengerId, UUID rideRequestId, Pageable pageable);

    Optional<Offer> findByIdAndPassengerId(UUID id, UUID passengerId);

    Page<Offer> findByDriverIdAndTripIdOrderByCreatedAtDescIdAsc(
            UUID driverId, UUID tripId, Pageable pageable);

    /** Band qatorlar o'tkazib yuboriladi, ularni keyingi ishga tushish yopadi. */
    @Modifying
    @Query(
            nativeQuery = true,
            value =
                    """
                    update offers set status = 'EXPIRED', version = version + 1
                    where id in (
                        select id from offers
                        where status = 'PENDING' and expires_at <= :now
                        order by id
                        for update skip locked)
                    """)
    int expireOverdue(Instant now);
}
