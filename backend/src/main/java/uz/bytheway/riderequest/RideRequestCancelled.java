package uz.bytheway.riderequest;

import java.util.UUID;

/** Shu tranzaksiyada e'lonning ochiq takliflari ham yopiladi. */
public record RideRequestCancelled(UUID requestId) {}
