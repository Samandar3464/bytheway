package uz.bytheway.riderequest;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.locationtech.jts.geom.LineString;

/**
 * @param passedPosition marshrutning shu ulushigacha bo'lgan yo'lovchilar ortda qolgan
 * @param earliestPickup bundan oldin yo'lovchi olib bo'lmaydi, odatda hozirgi vaqt
 */
public record DriverRoute(
        UUID driverId,
        LineString path,
        int radiusMeters,
        Instant departAt,
        Duration duration,
        int seats,
        Instant earliestPickup,
        double passedPosition) {}
