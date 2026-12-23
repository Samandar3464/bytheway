package uz.bytheway.riderequest.application;

import java.time.Clock;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.riderequest.DriverRoute;
import uz.bytheway.riderequest.Journey;
import uz.bytheway.riderequest.OpenRideRequest;
import uz.bytheway.riderequest.PassengerCandidate;
import uz.bytheway.riderequest.RideRequestApi;
import uz.bytheway.riderequest.domain.RideRequest;
import uz.bytheway.riderequest.domain.RideRequestRepository;

@Service
class RideRequestGateway implements RideRequestApi {

    private final RideRequestRepository requests;
    private final PassengerSearch search;
    private final Clock clock;

    RideRequestGateway(RideRequestRepository requests, PassengerSearch search, Clock clock) {
        this.requests = requests;
        this.search = search;
        this.clock = clock;
    }

    @Override
    @Transactional(readOnly = true)
    public OpenRideRequest requireOpen(UUID requestId, UUID passengerId) {
        return requests.findByIdAndPassengerId(requestId, passengerId)
                .map(this::openViewOf)
                .orElseThrow(RideRequestErrors::notFound);
    }

    @Override
    @Transactional(readOnly = true)
    public List<PassengerCandidate> findAlong(DriverRoute driver, int limit) {
        return search.findAlong(driver, limit);
    }

    @Override
    @Transactional(readOnly = true)
    public Map<UUID, Journey> findJourneys(Collection<UUID> requestIds) {
        return requests.findAllById(requestIds).stream()
                .collect(
                        Collectors.toMap(
                                RideRequest::id,
                                request -> new Journey(request.pickup(), request.dropoff())));
    }

    @Override
    @Transactional(propagation = Propagation.MANDATORY)
    public OpenRideRequest lockOpen(UUID requestId) {
        return requests.lock(requestId)
                .map(this::openViewOf)
                .orElseThrow(RideRequestErrors::notFound);
    }

    @Override
    @Transactional(propagation = Propagation.MANDATORY)
    public void markMatched(UUID requestId) {
        requests.findById(requestId)
                .orElseThrow(RideRequestErrors::notFound)
                .match(clock.instant());
    }

    private OpenRideRequest openViewOf(RideRequest request) {
        request.requireOpen(clock.instant());
        return new OpenRideRequest(
                request.id(),
                request.passengerId(),
                request.pickup(),
                request.dropoff(),
                request.departAt(),
                request.windowStart(),
                request.windowEnd(),
                request.partySize(),
                request.pricePerPerson());
    }
}
