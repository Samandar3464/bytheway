package uz.bytheway.matching.application;

import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.event.EventListener;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import uz.bytheway.matching.MatchFound;
import uz.bytheway.trip.TripPublished;

/** Yangi safar yo'lidagi yo'lovchilarni xabardor qiladi (F11). */
@Component
class NewTripListener {

    private final PassengerMatchingService passengers;
    private final ApplicationEventPublisher events;

    NewTripListener(PassengerMatchingService passengers, ApplicationEventPublisher events) {
        this.passengers = passengers;
        this.events = events;
    }

    /** Haydovchi e'lon qilish javobini shu qidiruvni kutmasdan oladi. */
    @Async
    @EventListener
    void announce(TripPublished event) {
        passengers
                .findFitting(event.driverId(), event.tripId())
                .forEach(passenger ->
                        events.publishEvent(
                                new MatchFound(passenger.passengerId(), passenger.requestId())));
    }
}
