package uz.bytheway.matching.application;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.driver.VehicleSummary;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.trip.TripCandidate;

/** Yo'lovchiga ko'rinadigan safar. Telefon va davlat raqami kelishuvgacha berilmaydi. */
public record MatchView(
        UUID tripId,
        String driverName,
        String vehicleModel,
        String vehicleColor,
        long pricePerPerson,
        int freeSeats,
        Instant departAt,
        Instant pickupAt,
        int pickupDistanceMeters,
        int dropoffDistanceMeters) {

    static MatchView of(
            TripCandidate trip, int freeSeats, UserSummary driver, VehicleSummary vehicle) {
        return new MatchView(
                trip.tripId(),
                driver.name(),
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
