package uz.bytheway.riderequest.application;

import java.time.Clock;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.riderequest.domain.RideRequestRepository;

@Component
class RideRequestExpiry {

    private final RideRequestRepository requests;
    private final Clock clock;

    RideRequestExpiry(RideRequestRepository requests, Clock clock) {
        this.requests = requests;
        this.clock = clock;
    }

    @Scheduled(cron = "0 * * * * *")
    @Transactional
    public void expireOverdue() {
        requests.expireOverdue(clock.instant());
    }
}
