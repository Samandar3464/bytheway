package uz.bytheway.riderequest.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.Version;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;
import org.locationtech.jts.geom.Point;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.GeoPoint;

/** Yo'lovchi e'loni. */
@Entity
@Table(name = "ride_requests")
public class RideRequest {

    @Id private UUID id;

    @Column(name = "passenger_id")
    private UUID passengerId;

    @JdbcTypeCode(SqlTypes.GEOGRAPHY)
    @Column(name = "pickup_point")
    private Point pickup;

    @JdbcTypeCode(SqlTypes.GEOGRAPHY)
    @Column(name = "dropoff_point")
    private Point dropoff;

    @Column(name = "departs_at")
    private Instant departAt;

    @Column(name = "window_start")
    private Instant windowStart;

    @Column(name = "window_end")
    private Instant windowEnd;

    @Column(name = "expiry_reminded")
    private boolean expiryReminded;

    @Column(name = "party_size")
    private int partySize;

    @Column(name = "price_per_person")
    private long pricePerPerson;

    @Enumerated(EnumType.STRING)
    private RideRequestStatus status;

    @Column(name = "created_at")
    private Instant createdAt;

    @Version private Long version;

    protected RideRequest() {}

    public static RideRequest open(
            UUID passengerId,
            GeoPoint pickup,
            GeoPoint dropoff,
            Instant departAt,
            Duration timeWindow,
            int partySize,
            long pricePerPerson,
            Instant now) {
        requireDifferent(pickup, dropoff);
        RideRequest request = new RideRequest();
        request.id = UUID.randomUUID();
        request.passengerId = passengerId;
        request.pickup = pickup.toPoint();
        request.dropoff = dropoff.toPoint();
        request.departAt = departAt;
        request.windowStart = departAt.minus(timeWindow);
        request.windowEnd = departAt.plus(timeWindow);
        request.partySize = partySize;
        request.pricePerPerson = pricePerPerson;
        request.status = RideRequestStatus.OPEN;
        request.createdAt = now;
        return request;
    }

    /**
     * @return joy haqiqatan o'zgargan bo'lsa, {@code true}
     */
    public boolean move(GeoPoint newPickup, GeoPoint newDropoff, Instant now) {
        requireOpen(now);
        requireDifferent(newPickup, newDropoff);
        if (newPickup.equals(pickup()) && newDropoff.equals(dropoff())) {
            return false;
        }
        pickup = newPickup.toPoint();
        dropoff = newDropoff.toPoint();
        return true;
    }

    private static void requireDifferent(GeoPoint pickup, GeoPoint dropoff) {
        if (pickup.equals(dropoff)) {
            throw new BusinessException(
                    BusinessException.Kind.INVALID,
                    "SAME_POINTS",
                    "Chiqish va tushish nuqtasi bir xil bo'lmasligi kerak");
        }
    }

    public void match(Instant now) {
        requireOpen(now);
        status = RideRequestStatus.MATCHED;
    }

    /**
     * Haydovchi kelishuvni bekor qilganda yo'lovchi e'lonni qaytadan yozmasligi uchun.
     *
     * @return vaqti o'tib ketmagan va qayta ochilgan bo'lsa, {@code true}
     */
    public boolean reopen(Instant now) {
        if (status != RideRequestStatus.MATCHED || !now.isBefore(windowEnd)) {
            return false;
        }
        status = RideRequestStatus.OPEN;
        return true;
    }

    /**
     * Yo'lovchi hali kutyapti. Muddati tugab yashiringan e'lon ham yana ko'rinadi.
     *
     * @param hiddenFor yashiringan e'lonni shu vaqt ichida qaytarish mumkin
     */
    public void extend(Duration extra, Duration hiddenFor, Instant now) {
        boolean waiting = status == RideRequestStatus.OPEN || status == RideRequestStatus.EXPIRED;
        if (!waiting || !now.isBefore(windowEnd.plus(hiddenFor))) {
            throw closed();
        }
        windowEnd = (now.isAfter(windowEnd) ? now : windowEnd).plus(extra);
        status = RideRequestStatus.OPEN;
        expiryReminded = false;
    }

    public void markReminded() {
        expiryReminded = true;
    }

    public void cancel(Instant now) {
        if (!statusAt(now).canBecome(RideRequestStatus.CANCELLED)) {
            throw closed();
        }
        status = RideRequestStatus.CANCELLED;
    }

    public void requireOpen(Instant now) {
        if (statusAt(now) != RideRequestStatus.OPEN) {
            throw closed();
        }
    }

    private static BusinessException closed() {
        return new BusinessException(
                BusinessException.Kind.CONFLICT,
                "RIDE_REQUEST_CLOSED",
                "E'lon yopilgan yoki muddati tugagan");
    }

    /** Muddat tugashi bazaga keyinroq yoziladi, foydalanuvchi esa uni darrov ko'rishi kerak. */
    public RideRequestStatus statusAt(Instant now) {
        boolean overdue = status.canBecome(RideRequestStatus.EXPIRED) && !now.isBefore(windowEnd);
        return overdue ? RideRequestStatus.EXPIRED : status;
    }

    public UUID id() {
        return id;
    }

    public UUID passengerId() {
        return passengerId;
    }

    public GeoPoint pickup() {
        return GeoPoint.from(pickup);
    }

    public GeoPoint dropoff() {
        return GeoPoint.from(dropoff);
    }

    public Instant departAt() {
        return departAt;
    }

    public Instant windowStart() {
        return windowStart;
    }

    public Instant windowEnd() {
        return windowEnd;
    }

    public int partySize() {
        return partySize;
    }

    public long pricePerPerson() {
        return pricePerPerson;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
