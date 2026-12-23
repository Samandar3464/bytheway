package uz.bytheway.trip.application;

import java.util.Collections;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.trip.Leg;
import uz.bytheway.trip.LockedTrip;
import uz.bytheway.trip.PassengerRoute;
import uz.bytheway.trip.TripApi;
import uz.bytheway.trip.TripCandidate;
import uz.bytheway.trip.TripRoute;
import uz.bytheway.trip.domain.Trip;
import uz.bytheway.trip.domain.TripRepository;
import uz.bytheway.trip.domain.TripStatus;
import uz.bytheway.trip.domain.TripTerms;

@Service
class TripGateway implements TripApi {

    private final TripRepository trips;
    private final TripSearch search;
    private final RoutePlanner routePlanner;

    TripGateway(TripRepository trips, TripSearch search, RoutePlanner routePlanner) {
        this.trips = trips;
        this.search = search;
        this.routePlanner = routePlanner;
    }

    @Override
    @Transactional(readOnly = true)
    public List<TripCandidate> findPassingBy(PassengerRoute passenger, int limit) {
        return search.findPassingBy(passenger, limit);
    }

    @Override
    @Transactional(readOnly = true)
    public Optional<TripCandidate> findPassingBy(UUID tripId, PassengerRoute passenger) {
        return search.findPassingBy(tripId, passenger);
    }

    @Override
    @Transactional(readOnly = true)
    public TripRoute requireOpenRoute(UUID tripId, UUID driverId) {
        Trip trip = trips.findByIdAndDriverId(tripId, driverId).orElseThrow(TripErrors::notFound);
        trip.requireOpen();
        TripTerms terms = trip.terms();
        return new TripRoute(
                trip.id(),
                trip.driverId(),
                trip.route(),
                trip.start(),
                trip.end(),
                trip.distanceMeters(),
                terms.radiusMeters(),
                terms.departAt(),
                trip.duration(),
                terms.seats());
    }

    /** Tranzaksiya ochilmagan: masofa tashqi servisda hisoblanadi. */
    @Override
    public List<Integer> extraDistances(TripRoute trip, List<Leg> legs) {
        if (legs.isEmpty()) {
            return List.of();
        }
        List<Integer> totals = routePlanner.distancesThrough(trip.start(), trip.end(), legs);
        if (totals.isEmpty()) {
            return Collections.nCopies(legs.size(), null);
        }
        return totals.stream()
                .map(total -> total == null ? null : extra(total, trip.distanceMeters()))
                .toList();
    }

    @Override
    @Transactional(propagation = Propagation.MANDATORY)
    public LockedTrip lockOpen(UUID tripId) {
        Trip trip = trips.lock(tripId).orElseThrow(TripErrors::notFound);
        trip.requireOpen();
        return new LockedTrip(
                trip.id(),
                trip.driverId(),
                trip.terms().seats(),
                trip.status() == TripStatus.ACTIVE);
    }

    private static Integer extra(int total, int direct) {
        return Math.max(0, total - direct);
    }
}
