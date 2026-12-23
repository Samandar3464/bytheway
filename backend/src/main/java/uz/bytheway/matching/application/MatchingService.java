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
import uz.bytheway.driver.DriverApi;
import uz.bytheway.driver.VehicleSummary;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.riderequest.OpenRideRequest;
import uz.bytheway.riderequest.RideRequestApi;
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
    private final Clock clock;
    private final int candidateLimit;
    private final RankingRule ranking;

    MatchingService(
            RideRequestApi rideRequests,
            TripApi trips,
            IdentityApi identity,
            DriverApi drivers,
            MatchingProperties properties,
            Clock clock) {
        this.rideRequests = rideRequests;
        this.trips = trips;
        this.identity = identity;
        this.drivers = drivers;
        this.clock = clock;
        candidateLimit = properties.candidateLimit();
        ranking =
                RankingRule.CLOSENESS
                        .weighted(properties.closenessWeight())
                        .plus(RankingRule.TIME.weighted(properties.timeWeight()))
                        .plus(RankingRule.PRICE.weighted(properties.priceWeight()));
    }

    public Page<MatchView> findTrips(UUID passengerId, UUID requestId, Pageable pageable) {
        OpenRideRequest request = rideRequests.requireOpen(requestId, passengerId);
        List<TripCandidate> ranked =
                trips.findPassingBy(routeOf(passengerId, request), candidateLimit).stream()
                        .sorted(Comparator.comparingDouble(trip -> ranking.penalty(trip, request)))
                        .toList();
        List<TripCandidate> shown =
                ranked.stream().skip(pageable.getOffset()).limit(pageable.getPageSize()).toList();
        return new PageImpl<>(describe(shown), pageable, ranked.size());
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

    private List<MatchView> describe(List<TripCandidate> candidates) {
        List<UUID> driverIds = candidates.stream().map(TripCandidate::driverId).distinct().toList();
        Map<UUID, UserSummary> names = identity.findUsers(driverIds);
        Map<UUID, VehicleSummary> vehicles = drivers.findVehicles(driverIds);
        return candidates.stream()
                .map(trip ->
                        MatchView.of(
                                trip, names.get(trip.driverId()), vehicles.get(trip.driverId())))
                .toList();
    }

    private static Instant laterOf(Instant first, Instant second) {
        return first.isAfter(second) ? first : second;
    }
}
