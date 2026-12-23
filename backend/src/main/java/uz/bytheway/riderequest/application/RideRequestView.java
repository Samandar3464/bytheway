package uz.bytheway.riderequest.application;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.riderequest.domain.RideRequest;
import uz.bytheway.riderequest.domain.RideRequestStatus;
import uz.bytheway.shared.GeoPoint;

public record RideRequestView(
        UUID id,
        RideRequestStatus status,
        GeoPoint pickup,
        GeoPoint dropoff,
        Instant departAt,
        Instant expiresAt,
        int partySize,
        long pricePerPerson) {

    static RideRequestView from(RideRequest request, Instant now) {
        return new RideRequestView(
                request.id(),
                request.statusAt(now),
                request.pickup(),
                request.dropoff(),
                request.departAt(),
                request.windowEnd(),
                request.partySize(),
                request.pricePerPerson());
    }
}
