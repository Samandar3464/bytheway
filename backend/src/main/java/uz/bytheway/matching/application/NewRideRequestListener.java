package uz.bytheway.matching.application;

import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import uz.bytheway.matching.PassengerFound;
import uz.bytheway.riderequest.RideRequestMoved;
import uz.bytheway.riderequest.RideRequestOpened;
import uz.bytheway.riderequest.RideRequestReopened;
import uz.bytheway.trip.TripCandidate;

/** Yo'ldagi haydovchiga yangi yo'lovchi chiqqanini aytadi (F7). */
@Component
class NewRideRequestListener {

    private final MatchingService trips;
    private final ApplicationEventPublisher events;

    NewRideRequestListener(MatchingService trips, ApplicationEventPublisher events) {
        this.trips = trips;
        this.events = events;
    }

    @Async
    @TransactionalEventListener
    void announce(RideRequestOpened event) {
        announce(event.passengerId(), event.requestId());
    }

    /** Yangi joy boshqa haydovchilarning yo'liga tushishi mumkin. */
    @Async
    @TransactionalEventListener
    void announce(RideRequestMoved event) {
        announce(event.passengerId(), event.requestId());
    }

    @Async
    @TransactionalEventListener
    void announce(RideRequestReopened event) {
        trips.findFitting(event.passengerId(), event.requestId()).stream()
                .filter(trip -> !trip.driverId().equals(event.releasedBy()))
                .forEach(this::tellDriver);
    }

    private void announce(UUID passengerId, UUID requestId) {
        trips.findFitting(passengerId, requestId).forEach(this::tellDriver);
    }

    private void tellDriver(TripCandidate trip) {
        events.publishEvent(new PassengerFound(trip.driverId(), trip.tripId()));
    }
}
