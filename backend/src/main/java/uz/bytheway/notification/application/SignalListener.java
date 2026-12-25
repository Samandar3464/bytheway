package uz.bytheway.notification.application;

import org.springframework.context.event.EventListener;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import uz.bytheway.booking.BookingCancelled;
import uz.bytheway.booking.BookingProgressed;
import uz.bytheway.booking.DriverDeparted;
import uz.bytheway.driver.DriverReviewed;
import uz.bytheway.driver.DriverRevoked;
import uz.bytheway.matching.MatchFound;
import uz.bytheway.matching.PassengerFound;
import uz.bytheway.offer.OfferAccepted;
import uz.bytheway.offer.OfferClosed;
import uz.bytheway.offer.OfferReceived;
import uz.bytheway.riderequest.RideRequestCancelledByAdmin;
import uz.bytheway.riderequest.RideRequestExpiring;
import uz.bytheway.trip.TripCancelledByAdmin;

/**
 * Hodisalarni signalga aylantiradi. Signal faqat tranzaksiya saqlangandan keyin ketadi, aks holda
 * ilova hali eski holatni o'qib olishi mumkin. Sekin ulanish so'rovni ushlab turmasligi uchun
 * yuborish alohida oqimda.
 */
@Component
class SignalListener {

    private final SignalSender sender;

    SignalListener(SignalSender sender) {
        this.sender = sender;
    }

    @Async
    @TransactionalEventListener
    void on(OfferReceived event) {
        sender.send(event.recipientId(), Signal.OFFER_RECEIVED);
    }

    @Async
    @TransactionalEventListener
    void on(OfferAccepted event) {
        sender.send(event.proposerId(), Signal.OFFER_ACCEPTED);
    }

    @Async
    @TransactionalEventListener
    void on(OfferClosed event) {
        sender.send(event.driverId(), Signal.OFFER_CLOSED);
        sender.send(event.passengerId(), Signal.OFFER_CLOSED);
    }

    @Async
    @TransactionalEventListener
    void on(BookingCancelled event) {
        sender.send(event.counterpartId(), Signal.BOOKING_CANCELLED);
    }

    @Async
    @TransactionalEventListener
    void on(BookingProgressed event) {
        sender.send(event.passengerId(), Signal.BOOKING_UPDATED);
    }

    @Async
    @TransactionalEventListener
    void on(DriverDeparted event) {
        sender.send(event.passengerId(), Signal.DRIVER_DEPARTED);
    }

    @Async
    @TransactionalEventListener
    void on(DriverReviewed event) {
        sender.send(event.driverId(), Signal.DRIVER_REVIEWED);
    }

    @Async
    @TransactionalEventListener
    void on(DriverRevoked event) {
        sender.send(event.driverId(), Signal.DRIVER_REVOKED);
    }

    @Async
    @TransactionalEventListener
    void on(TripCancelledByAdmin event) {
        sender.send(event.driverId(), Signal.TRIP_CANCELLED);
    }

    @Async
    @TransactionalEventListener
    void on(RideRequestCancelledByAdmin event) {
        sender.send(event.passengerId(), Signal.RIDE_REQUEST_CANCELLED);
    }

    @Async
    @TransactionalEventListener
    void on(RideRequestExpiring event) {
        sender.send(event.passengerId(), Signal.RIDE_REQUEST_EXPIRING);
    }

    @Async
    @EventListener
    void on(PassengerFound event) {
        sender.send(event.driverId(), Signal.PASSENGER_FOUND);
    }

    /** Qidiruv tranzaksiyadan tashqarida, saqlangan safar ustida ishlaydi. */
    @Async
    @EventListener
    void on(MatchFound event) {
        sender.send(event.passengerId(), Signal.MATCH_FOUND);
    }
}
