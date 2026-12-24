package uz.bytheway.trip.domain;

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
import org.locationtech.jts.geom.LineString;
import org.locationtech.jts.geom.Point;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.GeoPoint;

/** Haydovchi e'loni. */
@Entity
@Table(name = "trips")
public class Trip {

    private static final String CLOSED = "Safar allaqachon yakunlangan";

    @Id private UUID id;

    @Column(name = "driver_id")
    private UUID driverId;

    @Column(name = "vehicle_id")
    private UUID vehicleId;

    @JdbcTypeCode(SqlTypes.GEOGRAPHY)
    @Column(name = "start_point")
    private Point start;

    @JdbcTypeCode(SqlTypes.GEOGRAPHY)
    @Column(name = "end_point")
    private Point end;

    @JdbcTypeCode(SqlTypes.GEOGRAPHY)
    private LineString route;

    @Column(name = "distance_m")
    private int distanceMeters;

    @Column(name = "duration_s")
    private int durationSeconds;

    @Column(name = "departs_at")
    private Instant departAt;

    private int seats;

    @Column(name = "radius_m")
    private int radiusMeters;

    @Column(name = "price_per_person")
    private long pricePerPerson;

    @Enumerated(EnumType.STRING)
    private TripStatus status;

    @Column(name = "created_at")
    private Instant createdAt;

    @Version private Long version;

    protected Trip() {}

    public static Trip publish(
            UUID driverId,
            UUID vehicleId,
            GeoPoint start,
            GeoPoint end,
            PlannedRoute route,
            TripTerms terms,
            Instant now) {
        Trip trip = new Trip();
        trip.id = UUID.randomUUID();
        trip.driverId = driverId;
        trip.vehicleId = vehicleId;
        trip.start = start.toPoint();
        trip.end = end.toPoint();
        trip.route = route.path();
        trip.distanceMeters = route.distanceMeters();
        trip.durationSeconds = Math.toIntExact(route.duration().toSeconds());
        trip.departAt = terms.departAt();
        trip.seats = terms.seats();
        trip.radiusMeters = terms.radiusMeters();
        trip.pricePerPerson = terms.pricePerPerson();
        trip.status = TripStatus.PLANNED;
        trip.createdAt = now;
        return trip;
    }

    public void requireOpen() {
        if (status != TripStatus.PLANNED && status != TripStatus.ACTIVE) {
            throw closed();
        }
    }

    public void depart() {
        requireOpen();
        change(TripStatus.ACTIVE, "TRIP_ALREADY_STARTED", "Safar allaqachon boshlangan");
    }

    public void complete() {
        requireOpen();
        change(TripStatus.COMPLETED, "TRIP_NOT_STARTED", "Safar hali boshlanmagan");
    }

    public void cancel() {
        change(TripStatus.CANCELLED, "TRIP_CLOSED", CLOSED);
    }

    private void change(TripStatus next, String code, String message) {
        if (!status.canBecome(next)) {
            throw new BusinessException(BusinessException.Kind.CONFLICT, code, message);
        }
        status = next;
    }

    private static BusinessException closed() {
        return new BusinessException(BusinessException.Kind.CONFLICT, "TRIP_CLOSED", CLOSED);
    }

    public UUID id() {
        return id;
    }

    public UUID driverId() {
        return driverId;
    }

    public LineString route() {
        return route;
    }

    public GeoPoint start() {
        return GeoPoint.from(start);
    }

    public GeoPoint end() {
        return GeoPoint.from(end);
    }

    public int distanceMeters() {
        return distanceMeters;
    }

    public Duration duration() {
        return Duration.ofSeconds(durationSeconds);
    }

    public TripTerms terms() {
        return new TripTerms(departAt, seats, radiusMeters, pricePerPerson);
    }

    public TripStatus status() {
        return status;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
