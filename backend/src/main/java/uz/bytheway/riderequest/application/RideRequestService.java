package uz.bytheway.riderequest.application;

import java.time.Clock;
import java.time.Instant;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.riderequest.OpenRideRequest;
import uz.bytheway.riderequest.RideRequestApi;
import uz.bytheway.riderequest.domain.RideRequest;
import uz.bytheway.riderequest.domain.RideRequestRepository;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.DepartureTime;
import uz.bytheway.shared.GeoPoint;

/** Yo'lovchining o'z e'lonlari ustidagi amallari. */
@Service
public class RideRequestService implements RideRequestApi {

    private final RideRequestRepository requests;
    private final RideRequestProperties properties;
    private final Clock clock;

    RideRequestService(
            RideRequestRepository requests, RideRequestProperties properties, Clock clock) {
        this.requests = requests;
        this.properties = properties;
        this.clock = clock;
    }

    @Transactional
    public RideRequestView open(
            UUID passengerId,
            GeoPoint pickup,
            GeoPoint dropoff,
            Instant departAt,
            int partySize,
            long pricePerPerson) {
        Instant now = clock.instant();
        DepartureTime.requireNotPast(departAt, now);
        RideRequest request =
                RideRequest.open(
                        passengerId,
                        pickup,
                        dropoff,
                        departAt,
                        properties.timeWindow(),
                        partySize,
                        pricePerPerson,
                        now);
        return RideRequestView.from(requests.save(request), now);
    }

    @Transactional(readOnly = true)
    public Page<RideRequestView> list(UUID passengerId, Pageable pageable) {
        Instant now = clock.instant();
        return requests.findByPassengerIdOrderByCreatedAtDescIdAsc(passengerId, pageable)
                .map(request -> RideRequestView.from(request, now));
    }

    @Transactional
    public RideRequestView cancel(UUID passengerId, UUID requestId) {
        Instant now = clock.instant();
        RideRequest request = find(requestId, passengerId);
        request.cancel(now);
        return RideRequestView.from(request, now);
    }

    @Override
    @Transactional(readOnly = true)
    public OpenRideRequest requireOpen(UUID requestId, UUID passengerId) {
        RideRequest request = find(requestId, passengerId);
        request.requireOpen(clock.instant());
        return new OpenRideRequest(
                request.pickup(),
                request.dropoff(),
                request.departAt(),
                request.windowStart(),
                request.windowEnd(),
                request.partySize(),
                request.pricePerPerson());
    }

    private RideRequest find(UUID requestId, UUID passengerId) {
        return requests.findByIdAndPassengerId(requestId, passengerId)
                .orElseThrow(() ->
                        new BusinessException(
                                BusinessException.Kind.NOT_FOUND,
                                "RIDE_REQUEST_NOT_FOUND",
                                "E'lon topilmadi"));
    }
}
