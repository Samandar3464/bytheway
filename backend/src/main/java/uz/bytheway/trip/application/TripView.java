package uz.bytheway.trip.application;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.domain.Trip;
import uz.bytheway.trip.domain.TripStatus;
import uz.bytheway.trip.domain.TripTerms;

public record TripView(
        UUID id,
        TripStatus status,
        GeoPoint start,
        GeoPoint end,
        Instant departAt,
        int seats,
        double radiusKm,
        long pricePerPerson,
        int distanceMeters,
        long durationSeconds) {

    static TripView from(Trip trip) {
        TripTerms terms = trip.terms();
        return new TripView(
                trip.id(),
                trip.status(),
                trip.start(),
                trip.end(),
                terms.departAt(),
                terms.seats(),
                TripProperties.toKm(terms.radiusMeters()),
                terms.pricePerPerson(),
                trip.distanceMeters(),
                trip.duration().toSeconds());
    }
}
