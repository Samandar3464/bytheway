package uz.bytheway.matching.application;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.feedback.RatingSummary;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.riderequest.PassengerCandidate;
import uz.bytheway.shared.GeoPoint;

/**
 * Haydovchiga ko'rinadigan yo'lovchi. Telefon kelishuvgacha berilmaydi.
 *
 * @param passengerRating yo'lovchi hali baholanmagan bo'lsa, {@code null}
 * @param extraDistanceMeters marshrut servisi ishlamasa, {@code null}
 * @param passengerPhotoId rasm qo'yilmagan bo'lsa, {@code null}
 */
public record PassengerMatchView(
        UUID rideRequestId,
        String passengerName,
        UUID passengerPhotoId,
        RatingSummary passengerRating,
        GeoPoint pickup,
        GeoPoint dropoff,
        int partySize,
        long pricePerPerson,
        Instant pickupAt,
        Integer extraDistanceMeters) {

    static PassengerMatchView of(
            PassengerCandidate candidate,
            UserSummary passenger,
            RatingSummary rating,
            Integer extraDistanceMeters) {
        return new PassengerMatchView(
                candidate.requestId(),
                passenger.name(),
                passenger.photoId(),
                rating,
                candidate.pickup(),
                candidate.dropoff(),
                candidate.partySize(),
                candidate.pricePerPerson(),
                candidate.pickupAt(),
                extraDistanceMeters);
    }
}
