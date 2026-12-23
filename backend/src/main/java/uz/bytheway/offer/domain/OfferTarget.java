package uz.bytheway.offer.domain;

import java.util.UUID;

public record OfferTarget(UUID tripId, UUID rideRequestId) {}
