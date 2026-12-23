package uz.bytheway.trip.application;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import uz.bytheway.trip.PassengerRoute;
import uz.bytheway.trip.TripCandidate;

/** Marshrutlar bo'yicha geografik qidiruv. */
public interface TripSearch {

    List<TripCandidate> findPassingBy(PassengerRoute passenger, int limit);

    Optional<TripCandidate> findPassingBy(UUID tripId, PassengerRoute passenger);
}
