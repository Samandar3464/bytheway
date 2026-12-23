package uz.bytheway.riderequest;

import java.util.UUID;

public record RideRequestOpened(UUID requestId, UUID passengerId) {}
