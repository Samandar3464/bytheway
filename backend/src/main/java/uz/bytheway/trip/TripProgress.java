package uz.bytheway.trip;

import java.time.Duration;
import java.time.Instant;
import uz.bytheway.shared.GeoPoint;

/**
 * Yo'ldagi safar holati.
 *
 * @param routePosition marshrutning o'tilgan ulushi, 0 dan 1 gacha
 * @param location mashinaning marshrutdagi nuqtasi
 */
public record TripProgress(
        double routePosition,
        GeoPoint location,
        Instant updatedAt,
        int distanceMeters,
        Duration duration) {

    public boolean hasPassed(double position) {
        return routePosition > position;
    }

    public int metersTo(double position) {
        return (int) Math.round(ahead(position) * distanceMeters);
    }

    public Instant arrivalAt(double position) {
        return updatedAt.plusMillis(Math.round(ahead(position) * duration.toMillis()));
    }

    private double ahead(double position) {
        return Math.max(0, position - routePosition);
    }
}
