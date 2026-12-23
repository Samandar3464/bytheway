package uz.bytheway.trip;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.locationtech.jts.geom.LineString;
import uz.bytheway.shared.GeoPoint;

/** Haydovchining ochiq safari, unga yo'lovchi qidirish uchun. */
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
        int seats) {}
