package uz.bytheway.matching.application;

import java.time.Clock;
import java.time.Instant;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import uz.bytheway.booking.BookingApi;
import uz.bytheway.booking.SeatPlan;
import uz.bytheway.driver.DriverApi;
import uz.bytheway.driver.VehicleSummary;
import uz.bytheway.feedback.FeedbackApi;
import uz.bytheway.feedback.RatingSummary;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.riderequest.OpenRideRequest;
import uz.bytheway.riderequest.RideRequestApi;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.trip.PassengerRoute;
import uz.bytheway.trip.TripApi;
import uz.bytheway.trip.TripCandidate;

/** Yo'lovchi e'loniga mos safarlarni topadi va tartiblaydi. */
@Service
public class MatchingService {

    private final RideRequestApi rideRequests;
    private final TripApi trips;
    private final IdentityApi identity;
    private final DriverApi drivers;
    private final BookingApi bookings;
    private final FeedbackApi feedback;
    private final Clock clock;
    private final MatchingProperties properties;
    private final RankingRule baseRanking;

    MatchingService(
            RideRequestApi rideRequests,
            TripApi trips,
            IdentityApi identity,
            DriverApi drivers,
            BookingApi bookings,
            FeedbackApi feedback,
            MatchingProperties properties,
            Clock clock) {
        this.rideRequests = rideRequests;
        this.trips = trips;
        this.identity = identity;
        this.drivers = drivers;
        this.bookings = bookings;
        this.feedback = feedback;
        this.clock = clock;
        this.properties = properties;
        baseRanking =
                RankingRule.CLOSENESS
                        .weighted(properties.closenessWeight())
                        .plus(RankingRule.TIME.weighted(properties.timeWeight()))
                        .plus(RankingRule.PRICE.weighted(properties.priceWeight()));
    }

    public Page<MatchView> findTrips(UUID passengerId, UUID requestId, Pageable pageable) {
        OpenRideRequest request = rideRequests.requireOpen(requestId, passengerId);
        List<AvailableTrip> available = findAvailable(passengerId, request);
        Map<UUID, RatingSummary> ratings = feedback.findRatings(driversOf(available));
        RankingRule ranking =
                baseRanking.plus(
                        RankingRule.rating(ratings, properties.unratedScore())
                                .weighted(properties.ratingWeight()));
        List<AvailableTrip> ranked =
                available.stream()
                        .sorted(
                                Comparator.comparingDouble(
                                        found -> ranking.penalty(found.trip(), request)))
                        .toList();
        List<AvailableTrip> shown =
                ranked.stream().skip(pageable.getOffset()).limit(pageable.getPageSize()).toList();
        return new PageImpl<>(describe(shown, ratings), pageable, ranked.size());
    }

    /** Joylashuv faqat safari shu e'longa mos kelgan yo'lovchiga beriladi. */
    public MatchedDriverPlace findDriverPlace(UUID passengerId, UUID requestId, UUID tripId) {
        OpenRideRequest request = rideRequests.requireOpen(requestId, passengerId);
        TripCandidate trip =
                trips.findPassingBy(tripId, routeOf(passengerId, request))
                        .orElseThrow(MatchingService::noLongerMatches);
        return new MatchedDriverPlace(trips.requireDriverPlace(trip.tripId()), request.pickup());
    }

    List<TripCandidate> findFitting(UUID passengerId, UUID requestId) {
        OpenRideRequest request = rideRequests.requireOpen(requestId, passengerId);
        return findAvailable(passengerId, request).stream().map(AvailableTrip::trip).toList();
    }

    private List<AvailableTrip> findAvailable(UUID passengerId, OpenRideRequest request) {
        return withFreeSeats(
                trips.findPassingBy(routeOf(passengerId, request), properties.candidateLimit()),
                request.partySize());
    }

    private List<AvailableTrip> withFreeSeats(List<TripCandidate> candidates, int partySize) {
        Map<UUID, SeatPlan> plans =
                bookings.seatPlans(candidates.stream().map(TripCandidate::tripId).toList());
        return candidates.stream()
                .map(trip ->
                        new AvailableTrip(
                                trip,
                                trip.seats()
                                        - plans.get(trip.tripId()).occupiedWithin(trip.segment())))
                .filter(available -> available.freeSeats() >= partySize)
                .toList();
    }

    private PassengerRoute routeOf(UUID passengerId, OpenRideRequest request) {
        return new PassengerRoute(
                passengerId,
                request.pickup(),
                request.dropoff(),
                laterOf(request.windowStart(), clock.instant()),
                request.windowEnd(),
                request.partySize());
    }

    private List<MatchView> describe(List<AvailableTrip> shown, Map<UUID, RatingSummary> ratings) {
        List<UUID> driverIds = driversOf(shown);
        Map<UUID, UserSummary> names = identity.findUsers(driverIds);
        Map<UUID, VehicleSummary> vehicles = drivers.findVehicles(driverIds);
        return shown.stream()
                .map(available -> {
                    UUID driverId = available.trip().driverId();
                    return MatchView.of(
                            available.trip(),
                            available.freeSeats(),
                            names.get(driverId),
                            ratings.get(driverId),
                            vehicles.get(driverId));
                })
                .toList();
    }

    private static List<UUID> driversOf(List<AvailableTrip> found) {
        return found.stream().map(available -> available.trip().driverId()).distinct().toList();
    }

    private static BusinessException noLongerMatches() {
        return new BusinessException(
                BusinessException.Kind.NOT_FOUND,
                "TRIP_NOT_MATCHING",
                "Bu safar endi e'loningizga mos emas");
    }

    private static Instant laterOf(Instant first, Instant second) {
        return first.isAfter(second) ? first : second;
    }

    private record AvailableTrip(TripCandidate trip, int freeSeats) {}
}
