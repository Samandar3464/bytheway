package uz.bytheway.booking.domain;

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
import uz.bytheway.booking.NewBooking;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.shared.RouteSegment;

/** Ikki tomon rozi bo'lgan safar. Narx shu yerda qotiriladi va o'zgarmaydi. */
@Entity
@Table(name = "bookings")
public class Booking {

    @Id private UUID id;

    @Column(name = "offer_id")
    private UUID offerId;

    @Column(name = "trip_id")
    private UUID tripId;

    @Column(name = "ride_request_id")
    private UUID rideRequestId;

    @Column(name = "driver_id")
    private UUID driverId;

    @Column(name = "passenger_id")
    private UUID passengerId;

    @Column(name = "price_per_person")
    private long pricePerPerson;

    @Column(name = "party_size")
    private int partySize;

    @Column(name = "segment_start")
    private double segmentStart;

    @Column(name = "segment_end")
    private double segmentEnd;

    @JdbcTypeCode(SqlTypes.GEOGRAPHY)
    @Column(name = "pickup_point")
    private Point pickup;

    @JdbcTypeCode(SqlTypes.GEOGRAPHY)
    @Column(name = "dropoff_point")
    private Point dropoff;

    @Column(name = "pickup_at")
    private Instant pickupAt;

    @Enumerated(EnumType.STRING)
    private BookingStatus status;

    @Column(name = "created_at")
    private Instant createdAt;

    @Version private Long version;

    protected Booking() {}

    public static Booking confirm(NewBooking agreed, Instant now) {
        Booking booking = new Booking();
        booking.id = UUID.randomUUID();
        booking.offerId = agreed.offerId();
        booking.tripId = agreed.tripId();
        booking.rideRequestId = agreed.rideRequestId();
        booking.driverId = agreed.driverId();
        booking.passengerId = agreed.passengerId();
        booking.pricePerPerson = agreed.pricePerPerson();
        booking.partySize = agreed.partySize();
        booking.segmentStart = agreed.segment().start();
        booking.segmentEnd = agreed.segment().end();
        booking.pickup = agreed.pickup().toPoint();
        booking.dropoff = agreed.dropoff().toPoint();
        booking.pickupAt = agreed.pickupAt();
        booking.status = BookingStatus.ACCEPTED;
        booking.createdAt = now;
        return booking;
    }

    public void pickUp() {
        change(BookingStatus.PICKED_UP);
    }

    public void dropOff() {
        change(BookingStatus.COMPLETED);
    }

    public void markNoShow(Instant now, Duration wait) {
        if (now.isBefore(pickupAt.plus(wait))) {
            throw new BusinessException(
                    BusinessException.Kind.CONFLICT,
                    "NO_SHOW_TOO_EARLY",
                    "Yo'lovchini kelishilgan vaqtdan keyin ham biroz kuting");
        }
        change(BookingStatus.NO_SHOW);
    }

    private void change(BookingStatus next) {
        if (!status.canBecome(next)) {
            throw new BusinessException(
                    BusinessException.Kind.CONFLICT,
                    "BOOKING_STATUS_CHANGED",
                    "Kelishuv holati o'zgargan");
        }
        status = next;
    }

    public void cancel() {
        if (!status.canBecome(BookingStatus.CANCELLED)) {
            throw new BusinessException(
                    BusinessException.Kind.CONFLICT,
                    "BOOKING_CLOSED",
                    "Bu kelishuvni endi bekor qilib bo'lmaydi");
        }
        status = BookingStatus.CANCELLED;
    }

    public boolean involves(UUID userId) {
        return driverId.equals(userId) || passengerId.equals(userId);
    }

    public UUID counterpartOf(UUID userId) {
        return driverId.equals(userId) ? passengerId : driverId;
    }

    public UUID id() {
        return id;
    }

    public UUID tripId() {
        return tripId;
    }

    public UUID rideRequestId() {
        return rideRequestId;
    }

    public UUID passengerId() {
        return passengerId;
    }

    public UUID driverId() {
        return driverId;
    }

    public long pricePerPerson() {
        return pricePerPerson;
    }

    public int partySize() {
        return partySize;
    }

    public RouteSegment segment() {
        return new RouteSegment(segmentStart, segmentEnd);
    }

    public GeoPoint pickup() {
        return GeoPoint.from(pickup);
    }

    public GeoPoint dropoff() {
        return GeoPoint.from(dropoff);
    }

    public Instant pickupAt() {
        return pickupAt;
    }

    public BookingStatus status() {
        return status;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
