package uz.bytheway.riderequest.application;

import java.time.Clock;
import java.time.Instant;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.riderequest.RideRequestExpiring;
import uz.bytheway.riderequest.domain.RideRequestRepository;

/** Yo'lovchidan so'raydi, javob bo'lmasa e'lonni avval yashiradi, keyin bekor qiladi. */
@Component
class RideRequestExpiry {

    private final RideRequestRepository requests;
    private final RideRequestProperties properties;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    RideRequestExpiry(
            RideRequestRepository requests,
            RideRequestProperties properties,
            ApplicationEventPublisher events,
            Clock clock) {
        this.requests = requests;
        this.properties = properties;
        this.events = events;
        this.clock = clock;
    }

    @Scheduled(cron = "0 * * * * *")
    @Transactional
    public void advance() {
        Instant now = clock.instant();
        requests.lockExpiring(now, now.plus(properties.remindBefore()))
                .forEach(request -> {
                    request.markReminded();
                    events.publishEvent(
                            new RideRequestExpiring(request.id(), request.passengerId()));
                });
        requests.expireOverdue(now);
        requests.cancelAbandoned(now.minus(properties.cancelAfter()));
    }
}
