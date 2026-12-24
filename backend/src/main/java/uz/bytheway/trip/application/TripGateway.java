package uz.bytheway.trip.application;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Collections;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.DriverPlace;
import uz.bytheway.trip.Leg;
import uz.bytheway.trip.LockedTrip;
import uz.bytheway.trip.PassengerRoute;
import uz.bytheway.trip.TripApi;
import uz.bytheway.trip.TripCandidate;
import uz.bytheway.trip.TripProgress;
import uz.bytheway.trip.TripRoute;
import uz.bytheway.trip.application.TripPositions.Position;
import uz.bytheway.trip.domain.Trip;
import uz.bytheway.trip.domain.TripRepository;
import uz.bytheway.trip.domain.TripStatus;
import uz.bytheway.trip.domain.TripTerms;

@Service
class TripGateway implements TripApi {

    private final TripRepository trips;
    private final TripSearch search;
    private final RoutePlanner routePlanner;
    private final TripPositions positions;
    private final Clock clock;

    TripGateway(
            TripRepository trips,
            TripSearch search,
            RoutePlanner routePlanner,
            TripPositions positions,
            Clock clock) {
        this.trips = trips;
        this.search = search;
        this.routePlanner = routePlanner;
        this.positions = positions;
        this.clock = clock;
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
        Optional<Position> position = positions.find(tripId);
        return new TripRoute(
                trip.id(),
                trip.driverId(),
                trip.route(),
                trip.start(),
                trip.end(),
                trip.distanceMeters(),
                terms.radiusMeters(),
                position.map(found -> departureFrom(found, trip.duration()))
                        .orElse(terms.departAt()),
                trip.duration(),
                terms.seats(),
                position.map(Position::routePosition).orElse(0.0));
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
                trip.status() == TripStatus.ACTIVE,
                positions.find(tripId).map(Position::routePosition).orElse(0.0));
    }

    @Override
    @Transactional
    public void reportLocation(UUID tripId, UUID driverId, GeoPoint location) {
        if (!positions.advance(tripId, driverId, location, clock.instant())) {
            trips.findByIdAndDriverId(tripId, driverId).orElseThrow(TripErrors::notFound);
            throw TripErrors.notStarted();
        }
    }

    @Override
    @Transactional(readOnly = true)
    public Optional<TripProgress> findProgress(UUID tripId) {
        return positions
                .find(tripId)
                .flatMap(position ->
                        trips.findById(tripId)
                                .map(trip ->
                                        new TripProgress(
                                                position.routePosition(),
                                                position.location(),
                                                position.updatedAt(),
                                                trip.distanceMeters(),
                                                trip.duration())));
    }

    @Override
    @Transactional(readOnly = true)
    public DriverPlace requireDriverPlace(UUID tripId) {
        Trip trip = trips.findById(tripId).orElseThrow(TripErrors::notFound);
        trip.requireOpen();
        Instant departAt = trip.terms().departAt();
        return positions
                .find(tripId)
                .map(found -> new DriverPlace(true, found.location(), departAt, found.updatedAt()))
                .orElseGet(() -> new DriverPlace(false, trip.start(), departAt, null));
    }

    /** Haydovchi erta yoki kech yursa ham vaqt hozirgi o'rnidan hisoblanadi. */
    private static Instant departureFrom(Position position, Duration duration) {
        return position.updatedAt()
                .minusMillis(Math.round(position.routePosition() * duration.toMillis()));
    }

    private static Integer extra(int total, int direct) {
        return Math.max(0, total - direct);
    }
}
