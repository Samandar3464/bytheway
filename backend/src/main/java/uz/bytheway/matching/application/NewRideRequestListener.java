package uz.bytheway.matching.application;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import uz.bytheway.matching.PassengerFound;
import uz.bytheway.riderequest.RideRequestOpened;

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
        trips.findFitting(event.passengerId(), event.requestId())
                .forEach(trip ->
                        events.publishEvent(new PassengerFound(trip.driverId(), trip.tripId())));
    }
}
