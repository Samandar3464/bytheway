package uz.bytheway.offer.domain;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.shared.RouteSegment;

/** Taklif nima haqida: kim kimni qaysi bo'lakda va qachon olib ketadi. */
public record OfferSubject(
        UUID tripId,
        UUID rideRequestId,
        UUID driverId,
        UUID passengerId,
        int partySize,
        RouteSegment segment,
        Instant pickupAt) {}
