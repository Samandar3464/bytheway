package uz.bytheway.trip.application;

import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import uz.bytheway.shared.GeoPoint;

/** Yo'ldagi safarlarning marshrutdagi o'rni va haydovchining oxirgi nuqtasi. */
public interface TripPositions {

    void start(UUID tripId, Instant now);

    /**
     * Haydovchi orqaga qaytsa ham o'tilgan yo'l kamaymaydi.
     *
     * @return safar shu haydovchining yo'ldagi safari bo'lmasa {@code false}
     */
    boolean advance(UUID tripId, UUID driverId, GeoPoint location, Instant now);

    Optional<Position> find(UUID tripId);

    void remove(UUID tripId);

    /**
     * @param location haydovchining oxirgi nuqtasi, birinchi xabargacha marshrut boshi
     */
    record Position(double routePosition, GeoPoint location, Instant updatedAt) {}
}
