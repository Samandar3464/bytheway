package uz.bytheway.riderequest.application;

import java.time.Clock;
import java.time.Instant;
import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.riderequest.RideRequestCancelled;
import uz.bytheway.riderequest.RideRequestOpened;
import uz.bytheway.riderequest.domain.RideRequest;
import uz.bytheway.riderequest.domain.RideRequestRepository;
import uz.bytheway.shared.DepartureTime;
import uz.bytheway.shared.GeoPoint;

/** Yo'lovchining o'z e'lonlari ustidagi amallari. */
@Service
public class RideRequestService {

    private final RideRequestRepository requests;
    private final RideRequestProperties properties;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    RideRequestService(
            RideRequestRepository requests,
            RideRequestProperties properties,
            ApplicationEventPublisher events,
            Clock clock) {
        this.requests = requests;
        this.properties = properties;
        this.events = events;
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
        requests.save(request);
        events.publishEvent(new RideRequestOpened(request.id(), passengerId));
        return RideRequestView.from(request, now);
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
        RideRequest request =
                requests.lock(requestId)
                        .filter(found -> found.passengerId().equals(passengerId))
                        .orElseThrow(RideRequestErrors::notFound);
        request.cancel(now);
        events.publishEvent(new RideRequestCancelled(requestId));
        return RideRequestView.from(request, now);
    }
}
