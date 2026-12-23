package uz.bytheway.matching.application;

import java.time.Duration;
import uz.bytheway.riderequest.OpenRideRequest;
import uz.bytheway.trip.TripCandidate;

/** Saralash qoidasi: 0 eng mos, 1 eng nomaqbul. Qoida e'lonni yashirmaydi, faqat suradi. */
@FunctionalInterface
interface RankingRule {

    RankingRule CLOSENESS =
            (trip, request) ->
                    (trip.pickupDistanceMeters() + trip.dropoffDistanceMeters())
                            / (2.0 * trip.radiusMeters());

    RankingRule TIME =
            (trip, request) -> {
                Duration difference = Duration.between(request.departAt(), trip.pickupAt()).abs();
                Duration window = Duration.between(request.departAt(), request.windowEnd());
                return (double) difference.toMillis() / Math.max(1, window.toMillis());
            };

    /** Arzonroq safar yo'lovchi uchun yomon emas, faqat qimmatrog'i pastga tushadi. */
    RankingRule PRICE =
            (trip, request) -> {
                long excess = Math.max(0, trip.pricePerPerson() - request.pricePerPerson());
                return Math.min(1, (double) excess / Math.max(1, request.pricePerPerson()));
            };

    double penalty(TripCandidate trip, OpenRideRequest request);

    default RankingRule weighted(double weight) {
        return (trip, request) -> weight * penalty(trip, request);
    }

    default RankingRule plus(RankingRule other) {
        return (trip, request) -> penalty(trip, request) + other.penalty(trip, request);
    }
}
