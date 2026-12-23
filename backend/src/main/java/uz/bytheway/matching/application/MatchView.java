package uz.bytheway.matching.application;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.driver.VehicleSummary;
import uz.bytheway.feedback.RatingSummary;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.trip.TripCandidate;

/**
 * Yo'lovchiga ko'rinadigan safar. Telefon va davlat raqami kelishuvgacha berilmaydi.
 *
 * @param driverRating haydovchi hali baholanmagan bo'lsa, {@code null}
 * @param seats yo'lovchi o'tadigan bo'lakdagi bo'sh o'rinlar
 * @param driverPhotoId rasm qo'yilmagan bo'lsa, {@code null}
 */
public record MatchView(
        UUID tripId,
        String driverName,
        UUID driverPhotoId,
        RatingSummary driverRating,
        String vehicleModel,
        String vehicleColor,
        long pricePerPerson,
        int seats,
        Instant departAt,
        Instant pickupAt,
        int pickupDistanceMeters,
        int dropoffDistanceMeters) {

    static MatchView of(
            TripCandidate trip,
            int freeSeats,
            UserSummary driver,
            RatingSummary rating,
            VehicleSummary vehicle) {
        return new MatchView(
                trip.tripId(),
                driver.name(),
                driver.photoId(),
                rating,
                vehicle.model(),
                vehicle.color(),
                trip.pricePerPerson(),
                freeSeats,
                trip.departAt(),
                trip.pickupAt(),
                trip.pickupDistanceMeters(),
                trip.dropoffDistanceMeters());
    }
}
