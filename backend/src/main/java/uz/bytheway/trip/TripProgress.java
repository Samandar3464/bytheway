package uz.bytheway.trip;

import java.time.Duration;
import java.time.Instant;
import uz.bytheway.shared.GeoPoint;

/**
 * Yo'ldagi safar holati.
 *
 * @param routePosition marshrutning o'tilgan ulushi, 0 dan 1 gacha
 * @param location mashinaning haqiqiy joyi, marshrutdan chetda bo'lishi mumkin
 */
public record TripProgress(
        double routePosition,
        GeoPoint location,
        Instant updatedAt,
        int distanceMeters,
        Duration duration) {

    /** Marshrut bo'ylab qolgan masofa, o'tib ketilgan joy uchun 0. */
    public int metersTo(double position) {
        return (int) Math.round(Math.max(0, position - routePosition) * distanceMeters);
    }

    /** Safarning o'rtacha tezligida shuncha metr yurgandagi vaqt. */
    public Instant arrivalAfter(int meters) {
        return updatedAt.plusMillis(
                Math.round((double) meters / distanceMeters * duration.toMillis()));
    }
}
