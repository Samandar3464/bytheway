package uz.bytheway.riderequest.domain;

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

/** Yo'lovchining shabloni, undan e'lon tez to'ldiriladi. */
@Entity
@Table(name = "saved_requests")
public class SavedRequest implements Persistable<UUID> {

    @Id private UUID id;

    @Column(name = "passenger_id")
    private UUID passengerId;

    private String name;

    @JdbcTypeCode(SqlTypes.GEOGRAPHY)
    @Column(name = "pickup_point")
    private Point pickup;

    @JdbcTypeCode(SqlTypes.GEOGRAPHY)
    @Column(name = "dropoff_point")
    private Point dropoff;

    @Column(name = "party_size")
    private int partySize;

    @Column(name = "price_per_person")
    private long pricePerPerson;

    @Column(name = "created_at")
    private Instant createdAt;

    /** ID oldindan berilgani uchun Spring Data yangi yozuvni o'zi ajrata olmaydi. */
    @Transient private boolean stored;

    protected SavedRequest() {}

    public static SavedRequest create(
            UUID passengerId,
            String name,
            GeoPoint pickup,
            GeoPoint dropoff,
            int partySize,
            long pricePerPerson,
            Instant now) {
        SavedRequest request = new SavedRequest();
        request.id = UUID.randomUUID();
        request.passengerId = passengerId;
        request.name = name.strip();
        request.pickup = pickup.toPoint();
        request.dropoff = dropoff.toPoint();
        request.partySize = partySize;
        request.pricePerPerson = pricePerPerson;
        request.createdAt = now;
        return request;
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

    public GeoPoint pickup() {
        return GeoPoint.from(pickup);
    }

    public GeoPoint dropoff() {
        return GeoPoint.from(dropoff);
    }

    public int partySize() {
        return partySize;
    }

    public long pricePerPerson() {
        return pricePerPerson;
    }
}
