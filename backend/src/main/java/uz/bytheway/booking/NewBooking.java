package uz.bytheway.booking;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.shared.RouteSegment;

public record NewBooking(
        UUID offerId,
        UUID tripId,
        UUID rideRequestId,
        UUID driverId,
        UUID passengerId,
        long pricePerPerson,
        int partySize,
        RouteSegment segment,
        GeoPoint pickup,
        GeoPoint dropoff,
        Instant pickupAt) {}
