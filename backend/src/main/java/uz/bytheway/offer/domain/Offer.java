package uz.bytheway.offer.domain;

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
import uz.bytheway.shared.RouteSegment;

/**
 * Bitta narx taklifi. Yangi narx avvalgisini o'zgartirmaydi, uning o'rniga yangi taklif bo'ladi.
 */
@Entity
@Table(name = "offers")
public class Offer {

    @Id private UUID id;

    @Column(name = "trip_id")
    private UUID tripId;

    @Column(name = "ride_request_id")
    private UUID rideRequestId;

    @Column(name = "driver_id")
    private UUID driverId;

    @Column(name = "passenger_id")
    private UUID passengerId;

    @Enumerated(EnumType.STRING)
    @Column(name = "proposed_by")
    private Side proposedBy;

    @Column(name = "price_per_person")
    private long pricePerPerson;

    @Column(name = "party_size")
    private int partySize;

    @Column(name = "segment_start")
    private double segmentStart;

    @Column(name = "segment_end")
    private double segmentEnd;

    @Column(name = "pickup_at")
    private Instant pickupAt;

    @Column(name = "previous_offer_id")
    private UUID previousOfferId;

    @Enumerated(EnumType.STRING)
    private OfferStatus status;

    @Column(name = "expires_at")
    private Instant expiresAt;

    @Column(name = "created_at")
    private Instant createdAt;

    @Version private Long version;

    protected Offer() {}

    public static Offer propose(
            OfferSubject subject, UUID proposerId, long price, Instant expiresAt, Instant now) {
        Offer offer = new Offer();
        offer.id = UUID.randomUUID();
        offer.tripId = subject.tripId();
        offer.rideRequestId = subject.rideRequestId();
        offer.driverId = subject.driverId();
        offer.passengerId = subject.passengerId();
        offer.partySize = subject.partySize();
        offer.segmentStart = subject.segment().start();
        offer.segmentEnd = subject.segment().end();
        offer.pickupAt = subject.pickupAt();
        offer.proposedBy = offer.sideOf(proposerId);
        offer.pricePerPerson = price;
        offer.status = OfferStatus.PENDING;
        offer.expiresAt = expiresAt;
        offer.createdAt = now;
        return offer;
    }

    public void accept(UUID userId, Instant now) {
        answer(userId, OfferStatus.ACCEPTED, now);
    }

    public void reject(UUID userId, Instant now) {
        answer(userId, OfferStatus.REJECTED, now);
    }

    /** Avvalgi taklif yopiladi, yangisi esa qarshi tomonning javobini kutadi. */
    public Offer counter(UUID userId, long price, Instant newExpiresAt, Instant now) {
        answer(userId, OfferStatus.COUNTERED, now);
        Offer next = propose(subject(), userId, price, newExpiresAt, now);
        next.previousOfferId = id;
        return next;
    }

    /** Taklifni yuborgan tomon qaytarib oladi. */
    public void withdraw(UUID userId, Instant now) {
        if (sideOf(userId) != proposedBy) {
            throw forbidden("Taklifni faqat uni yuborgan tomon bekor qiladi");
        }
        change(OfferStatus.CANCELLED, now);
    }

    /** Safar yoki e'lon yopilganda tizim yopadi. */
    public void close() {
        if (status.canBecome(OfferStatus.CANCELLED)) {
            status = OfferStatus.CANCELLED;
        }
    }

    public void expire() {
        if (status.canBecome(OfferStatus.EXPIRED)) {
            status = OfferStatus.EXPIRED;
        }
    }

    /** Muddat tugashi bazaga keyinroq yoziladi, eskirgan taklif esa darrov kuchini yo'qotadi. */
    public OfferStatus statusAt(Instant now) {
        boolean overdue = status == OfferStatus.PENDING && !now.isBefore(expiresAt);
        return overdue ? OfferStatus.EXPIRED : status;
    }

    public void requireRecipient(UUID userId) {
        if (sideOf(userId) != proposedBy.opposite()) {
            throw forbidden("Taklifga faqat uni olgan tomon javob beradi");
        }
    }

    private void answer(UUID userId, OfferStatus answer, Instant now) {
        requireRecipient(userId);
        change(answer, now);
    }

    private void change(OfferStatus next, Instant now) {
        requirePending(now);
        status = next;
    }

    public void requirePending(Instant now) {
        OfferStatus current = statusAt(now);
        if (current == OfferStatus.EXPIRED) {
            throw conflict("OFFER_EXPIRED", "Taklif muddati tugagan");
        }
        if (current != OfferStatus.PENDING) {
            throw conflict("OFFER_CLOSED", "Taklif allaqachon yopilgan");
        }
    }

    private Side sideOf(UUID userId) {
        if (driverId.equals(userId)) {
            return Side.DRIVER;
        }
        if (passengerId.equals(userId)) {
            return Side.PASSENGER;
        }
        throw new BusinessException(
                BusinessException.Kind.NOT_FOUND, "OFFER_NOT_FOUND", "Taklif topilmadi");
    }

    private static BusinessException forbidden(String message) {
        return new BusinessException(
                BusinessException.Kind.FORBIDDEN, "OFFER_NOT_YOUR_TURN", message);
    }

    private static BusinessException conflict(String code, String message) {
        return new BusinessException(BusinessException.Kind.CONFLICT, code, message);
    }

    public OfferSubject subject() {
        return new OfferSubject(
                tripId,
                rideRequestId,
                driverId,
                passengerId,
                partySize,
                new RouteSegment(segmentStart, segmentEnd),
                pickupAt);
    }

    public boolean isProposedBy(UUID userId) {
        return sideOf(userId) == proposedBy;
    }

    /** Boshqa odamning taklifida ham xato bermaydi, {@link #isProposedBy} dan farqi shu. */
    public boolean isSentByPassenger(UUID userId) {
        return proposedBy == Side.PASSENGER && passengerId.equals(userId);
    }

    public UUID counterpartOf(UUID userId) {
        return sideOf(userId) == Side.DRIVER ? passengerId : driverId;
    }

    public UUID id() {
        return id;
    }

    public long pricePerPerson() {
        return pricePerPerson;
    }

    public Side proposedBy() {
        return proposedBy;
    }

    public OfferStatus status() {
        return status;
    }

    public Instant expiresAt() {
        return expiresAt;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
