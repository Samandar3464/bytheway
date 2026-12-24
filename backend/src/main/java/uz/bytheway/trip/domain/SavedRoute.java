package uz.bytheway.trip.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.PostLoad;
import jakarta.persistence.PostPersist;
import jakarta.persistence.Table;
import jakarta.persistence.Transient;
import java.time.Instant;
import java.util.UUID;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;
import org.locationtech.jts.geom.Point;
import org.springframework.data.domain.Persistable;
import uz.bytheway.shared.GeoPoint;

/** Haydovchining doimiy yo'nalishi, undan e'lon tez to'ldiriladi. */
@Entity
@Table(name = "saved_routes")
public class SavedRoute implements Persistable<UUID> {

    @Id private UUID id;

    @Column(name = "driver_id")
    private UUID driverId;

    private String name;

    @JdbcTypeCode(SqlTypes.GEOGRAPHY)
    @Column(name = "start_point")
    private Point start;

    @JdbcTypeCode(SqlTypes.GEOGRAPHY)
    @Column(name = "end_point")
    private Point end;

    @Column(name = "radius_m")
    private int radiusMeters;

    private int seats;

    @Column(name = "price_per_person")
    private long pricePerPerson;

    @Column(name = "created_at")
    private Instant createdAt;

    /** ID oldindan berilgani uchun Spring Data yangi yozuvni o'zi ajrata olmaydi. */
    @Transient private boolean stored;

    protected SavedRoute() {}

    public static SavedRoute create(
            UUID driverId,
            String name,
            GeoPoint start,
            GeoPoint end,
            int radiusMeters,
            int seats,
            long pricePerPerson,
            Instant now) {
        SavedRoute route = new SavedRoute();
        route.id = UUID.randomUUID();
        route.driverId = driverId;
        route.name = name.strip();
        route.start = start.toPoint();
        route.end = end.toPoint();
        route.radiusMeters = radiusMeters;
        route.seats = seats;
        route.pricePerPerson = pricePerPerson;
        route.createdAt = now;
        return route;
    }

    @PostLoad
    @PostPersist
    void markStored() {
        stored = true;
    }

    @Override
    public UUID getId() {
        return id;
    }

    @Override
    public boolean isNew() {
        return !stored;
    }

    public String name() {
        return name;
    }

    public GeoPoint start() {
        return GeoPoint.from(start);
    }

    public GeoPoint end() {
        return GeoPoint.from(end);
    }

    public int radiusMeters() {
        return radiusMeters;
    }

    public int seats() {
        return seats;
    }

    public long pricePerPerson() {
        return pricePerPerson;
    }
}
