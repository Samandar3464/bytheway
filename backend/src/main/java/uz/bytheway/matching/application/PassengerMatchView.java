package uz.bytheway.matching.application;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.riderequest.PassengerCandidate;
import uz.bytheway.shared.GeoPoint;

/**
 * Haydovchiga ko'rinadigan yo'lovchi. Telefon kelishuvgacha berilmaydi.
 *
 * @param extraDistanceMeters marshrut servisi ishlamasa, {@code null}
 */
public record PassengerMatchView(
        UUID rideRequestId,
        String passengerName,
        GeoPoint pickup,
        GeoPoint dropoff,
        int partySize,
        long pricePerPerson,
        Instant pickupAt,
        Integer extraDistanceMeters) {

    static PassengerMatchView of(
            PassengerCandidate candidate, UserSummary passenger, Integer extraDistanceMeters) {
        return new PassengerMatchView(
                candidate.requestId(),
                passenger.name(),
                candidate.pickup(),
                candidate.dropoff(),
                candidate.partySize(),
                candidate.pricePerPerson(),
                candidate.pickupAt(),
                extraDistanceMeters);
    }
}
