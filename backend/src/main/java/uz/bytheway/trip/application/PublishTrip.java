package uz.bytheway.trip.application;

import java.time.Instant;
import uz.bytheway.shared.GeoPoint;

/**
 * @param radiusKm berilmasa, sozlamadagi boshlang'ich radius olinadi
 */
public record PublishTrip(
        GeoPoint start,
        GeoPoint end,
        Instant departAt,
        int seats,
        Double radiusKm,
        long pricePerPerson) {}
