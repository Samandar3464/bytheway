package uz.bytheway.riderequest;

import java.util.UUID;

/**
 * E'lon tez orada haydovchilarga ko'rinmay qoladi, yo'lovchi uni uzaytirishi yoki yopishi kerak.
 */
public record RideRequestExpiring(UUID requestId, UUID passengerId) {}
