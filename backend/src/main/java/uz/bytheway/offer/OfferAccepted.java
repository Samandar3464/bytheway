package uz.bytheway.offer;

import java.util.UUID;

public record OfferAccepted(UUID offerId, UUID bookingId, UUID proposerId) {}
