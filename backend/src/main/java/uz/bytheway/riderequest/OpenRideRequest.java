package uz.bytheway.riderequest;

import java.time.Instant;
import uz.bytheway.shared.GeoPoint;

public record OpenRideRequest(
        GeoPoint pickup,
        GeoPoint dropoff,
        Instant departAt,
        Instant windowStart,
        Instant windowEnd,
        int partySize,
        long pricePerPerson) {}
