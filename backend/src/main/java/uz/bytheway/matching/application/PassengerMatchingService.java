package uz.bytheway.matching.application;

import java.time.Clock;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.IntStream;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import uz.bytheway.booking.BookingApi;
import uz.bytheway.booking.SeatPlan;
import uz.bytheway.feedback.FeedbackApi;
import uz.bytheway.feedback.RatingSummary;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.riderequest.DriverRoute;
import uz.bytheway.riderequest.PassengerCandidate;
import uz.bytheway.riderequest.RideRequestApi;
import uz.bytheway.trip.Leg;
import uz.bytheway.trip.TripApi;
import uz.bytheway.trip.TripRoute;

/** Haydovchi safariga mos yo'lovchilarni topadi, yo'lga eng yaqini birinchi. */
@Service
public class PassengerMatchingService {

    private final TripApi trips;
    private final RideRequestApi rideRequests;
    private final BookingApi bookings;
    private final IdentityApi identity;
    private final FeedbackApi feedback;
    private final Clock clock;
    private final int candidateLimit;

    PassengerMatchingService(
            TripApi trips,
            RideRequestApi rideRequests,
            BookingApi bookings,
            IdentityApi identity,
            FeedbackApi feedback,
            MatchingProperties properties,
            Clock clock) {
        this.trips = trips;
        this.rideRequests = rideRequests;
        this.bookings = bookings;
        this.identity = identity;
        this.feedback = feedback;
        this.clock = clock;
        candidateLimit = properties.candidateLimit();
    }

    /** Tranzaksiya ochilmaydi: qo'shimcha yo'l tashqi servisda hisoblanadi. */
    public Page<PassengerMatchView> findPassengers(UUID driverId, UUID tripId, Pageable pageable) {
        TripRoute trip = trips.requireOpenRoute(tripId, driverId);
        List<PassengerCandidate> fitting = findFitting(trip);
        List<PassengerCandidate> shown =
                fitting.stream().skip(pageable.getOffset()).limit(pageable.getPageSize()).toList();
        return new PageImpl<>(describe(trip, shown), pageable, fitting.size());
    }

    List<PassengerCandidate> findFitting(UUID driverId, UUID tripId) {
        return findFitting(trips.requireOpenRoute(tripId, driverId));
    }

    private List<PassengerCandidate> findFitting(TripRoute trip) {
        SeatPlan plan = bookings.seatPlans(List.of(trip.tripId())).get(trip.tripId());
        return rideRequests.findAlong(routeOf(trip), candidateLimit).stream()
                .filter(candidate ->
                        plan.occupiedWithin(candidate.segment()) + candidate.partySize()
                                <= trip.seats())
                .toList();
    }

    private DriverRoute routeOf(TripRoute trip) {
        return new DriverRoute(
                trip.driverId(),
                trip.path(),
                trip.radiusMeters(),
                trip.departAt(),
                trip.duration(),
                trip.seats(),
                clock.instant(),
                trip.passedPosition());
    }

    private List<PassengerMatchView> describe(TripRoute trip, List<PassengerCandidate> shown) {
        List<UUID> passengerIds =
                shown.stream().map(PassengerCandidate::passengerId).distinct().toList();
        Map<UUID, UserSummary> passengers = identity.findUsers(passengerIds);
        Map<UUID, RatingSummary> ratings = feedback.findRatings(passengerIds);
        List<Integer> extraDistances =
                trips.extraDistances(
                        trip,
                        shown.stream()
                                .map(found -> new Leg(found.pickup(), found.dropoff()))
                                .toList());
        return IntStream.range(0, shown.size())
                .mapToObj(index ->
                        PassengerMatchView.of(
                                shown.get(index),
                                passengers.get(shown.get(index).passengerId()),
                                ratings.get(shown.get(index).passengerId()),
                                extraDistances.get(index)))
                .toList();
    }
}
