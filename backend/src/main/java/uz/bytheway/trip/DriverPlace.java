package uz.bytheway.trip;

import java.time.Instant;
import uz.bytheway.shared.GeoPoint;

/**
 * Haydovchi hozir qayerda ekani.
 *
 * @param location yo'lda bo'lsa marshrutdagi o'rni, aks holda safar boshlanadigan joy
 * @param updatedAt yo'lga chiqmagan bo'lsa, {@code null}
 */
public record DriverPlace(
        boolean onTheWay, GeoPoint location, Instant departAt, Instant updatedAt) {}
