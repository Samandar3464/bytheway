package uz.bytheway.riderequest;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.shared.GeoPoint;

public record OpenRideRequest(
        UUID id,
        UUID passengerId,
        GeoPoint pickup,
        GeoPoint dropoff,
        Instant departAt,
        Instant windowStart,
        Instant windowEnd,
        int partySize,
        long pricePerPerson) {}
