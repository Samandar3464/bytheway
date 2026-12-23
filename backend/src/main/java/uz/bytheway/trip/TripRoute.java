package uz.bytheway.trip;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.locationtech.jts.geom.LineString;
import uz.bytheway.shared.GeoPoint;

/**
 * Haydovchining ochiq safari, unga yo'lovchi qidirish uchun.
 *
 * @param departAt yo'ldagi safarda hozirgi o'rniga qarab tuzatilgan jo'nash vaqti
 * @param passedPosition marshrutning o'tilgan ulushi, yo'lga chiqmagan bo'lsa 0
 */
public record TripRoute(
        UUID tripId,
        UUID driverId,
        LineString path,
        GeoPoint start,
        GeoPoint end,
        int distanceMeters,
        int radiusMeters,
        Instant departAt,
        Duration duration,
        int seats,
        double passedPosition) {}
