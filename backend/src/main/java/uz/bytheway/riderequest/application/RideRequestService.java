package uz.bytheway.riderequest.application;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.event.EventListener;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.booking.PassengerReleased;
import uz.bytheway.identity.UserBlocked;
import uz.bytheway.riderequest.RideRequestCancelled;
import uz.bytheway.riderequest.RideRequestCancelledByAdmin;
import uz.bytheway.riderequest.RideRequestMoved;
import uz.bytheway.riderequest.RideRequestOpened;
import uz.bytheway.riderequest.RideRequestReopened;
import uz.bytheway.riderequest.domain.RideRequest;
import uz.bytheway.riderequest.domain.RideRequestRepository;
import uz.bytheway.shared.AdminActed;
import uz.bytheway.shared.AdminAction;
import uz.bytheway.shared.AppSettings;
import uz.bytheway.shared.AppSettings.Setting;
import uz.bytheway.shared.DepartureTime;
import uz.bytheway.shared.GeoPoint;

/** Yo'lovchining o'z e'lonlari ustidagi amallari. */
@Service
public class RideRequestService {

    private final RideRequestRepository requests;
    private final AppSettings settings;
    private final RideRequestProperties properties;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    RideRequestService(
            RideRequestRepository requests,
            AppSettings settings,
            RideRequestProperties properties,
            ApplicationEventPublisher events,
            Clock clock) {
        this.requests = requests;
        this.settings = settings;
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
                        settings.minutes(Setting.TIME_WINDOW_MINUTES),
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

    /** Haydovchi bilan kelishilmagan e'lonning joyi o'zgaradi. */
    @Transactional
    public RideRequestView move(
            UUID passengerId, UUID requestId, GeoPoint pickup, GeoPoint dropoff) {
        Instant now = clock.instant();
        RideRequest request = lockOwn(passengerId, requestId);
        if (request.move(pickup, dropoff, now)) {
            events.publishEvent(new RideRequestMoved(requestId, passengerId));
        }
        return RideRequestView.from(request, now);
    }

    /**
     * Kechroq chiqadigan haydovchilar ham endi mos kelishi mumkin, shuning uchun ularga aytiladi.
     */
    @Transactional
    public RideRequestView extend(UUID passengerId, UUID requestId, Duration extra) {
        Instant now = clock.instant();
        RideRequest request = lockOwn(passengerId, requestId);
        request.extend(extra, properties.cancelAfter(), now);
        events.publishEvent(new RideRequestOpened(requestId, passengerId));
        return RideRequestView.from(request, now);
    }

    @Transactional
    public RideRequestView cancel(UUID passengerId, UUID requestId) {
        Instant now = clock.instant();
        RideRequest request = lockOwn(passengerId, requestId);
        cancel(request, now);
        return RideRequestView.from(request, now);
    }

    @Transactional
    public RideRequestView cancelByAdmin(UUID adminId, UUID requestId, String reason) {
        Instant now = clock.instant();
        RideRequest request = requests.lock(requestId).orElseThrow(RideRequestErrors::notFound);
        cancel(request, now);
        UUID passengerId = request.passengerId();
        events.publishEvent(new RideRequestCancelledByAdmin(requestId, passengerId));
        events.publishEvent(
                new AdminActed(
                        adminId,
                        AdminAction.RIDE_REQUEST_CANCELLED,
                        requestId,
                        passengerId,
                        reason));
        return RideRequestView.from(request, now);
    }

    /**
     * Bloklash bilan bir tranzaksiyada: bloklangan yo'lovchining e'loni haydovchilarga chiqmaydi.
     */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void cancelAll(UserBlocked event) {
        Instant now = clock.instant();
        requests.lockOpen(event.userId(), now).forEach(request -> cancel(request, now));
    }

    /** Kelishuv bilan bir tranzaksiyada: yo'lovchi safarsiz va e'lonsiz qolmasligi kerak. */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void reopen(PassengerReleased event) {
        requests.lock(event.rideRequestId())
                .filter(request -> request.reopen(clock.instant()))
                .ifPresent(request ->
                        events.publishEvent(
                                new RideRequestReopened(
                                        request.id(), request.passengerId(), event.driverId())));
    }

    private RideRequest lockOwn(UUID passengerId, UUID requestId) {
        return requests.lock(requestId)
                .filter(found -> found.passengerId().equals(passengerId))
                .orElseThrow(RideRequestErrors::notFound);
    }

    private void cancel(RideRequest request, Instant now) {
        request.cancel(now);
        events.publishEvent(new RideRequestCancelled(request.id()));
    }
}
