package uz.bytheway.trip;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.shared.RouteSegment;

/**
 * @param pickupAt haydovchi chiqish joyiga taxminan yetib keladigan vaqt
 */
public record TripCandidate(
        UUID tripId,
        UUID driverId,
        long pricePerPerson,
        int seats,
        int radiusMeters,
        Instant departAt,
        Instant pickupAt,
        int pickupDistanceMeters,
        int dropoffDistanceMeters,
        RouteSegment segment) {}
