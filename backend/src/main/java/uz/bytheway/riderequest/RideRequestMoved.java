package uz.bytheway.riderequest;

import java.util.UUID;

/** Shu tranzaksiyada eski joyga berilgan ochiq takliflar yopiladi. */
public record RideRequestMoved(UUID requestId, UUID passengerId) {}
