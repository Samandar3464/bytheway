package uz.bytheway.trip;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.shared.GeoPoint;

/**
 * @param earliestPickup haydovchi chiqish joyiga shu vaqtdan oldin yetib kelmasligi kerak
 */
public record PassengerRoute(
        UUID passengerId,
        GeoPoint pickup,
        GeoPoint dropoff,
        Instant earliestPickup,
        Instant latestPickup,
        int partySize) {}
