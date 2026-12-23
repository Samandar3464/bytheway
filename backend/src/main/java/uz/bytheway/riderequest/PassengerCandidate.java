package uz.bytheway.riderequest;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.shared.RouteSegment;

/** Haydovchining yo'lidagi yo'lovchi. */
public record PassengerCandidate(
        UUID requestId,
        UUID passengerId,
        GeoPoint pickup,
        GeoPoint dropoff,
        int partySize,
        long pricePerPerson,
        Instant pickupAt,
        RouteSegment segment) {}
