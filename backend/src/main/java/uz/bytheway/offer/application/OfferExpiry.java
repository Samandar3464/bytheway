package uz.bytheway.offer.application;

import java.time.Clock;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.offer.domain.OfferRepository;

@Component
class OfferExpiry {

    private final OfferRepository offers;
    private final Clock clock;

    OfferExpiry(OfferRepository offers, Clock clock) {
        this.offers = offers;
        this.clock = clock;
    }

    @Scheduled(cron = "30 * * * * *")
    @Transactional
    public void expireOverdue() {
        offers.expireOverdue(clock.instant());
    }
}
