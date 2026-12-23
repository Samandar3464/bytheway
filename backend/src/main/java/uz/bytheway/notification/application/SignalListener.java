package uz.bytheway.notification.application;

import org.springframework.context.event.EventListener;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import org.springframework.transaction.event.TransactionalEventListener;
import uz.bytheway.booking.BookingCancelled;
import uz.bytheway.booking.BookingProgressed;
import uz.bytheway.booking.DriverDeparted;
import uz.bytheway.matching.MatchFound;
import uz.bytheway.matching.PassengerFound;
import uz.bytheway.offer.OfferAccepted;
import uz.bytheway.offer.OfferClosed;
import uz.bytheway.offer.OfferReceived;

/**
 * Hodisalarni signalga aylantiradi. Signal faqat tranzaksiya saqlangandan keyin ketadi, aks holda
 * ilova hali eski holatni o'qib olishi mumkin. Sekin ulanish so'rovni ushlab turmasligi uchun
 * yuborish alohida oqimda.
 */
@Component
class SignalListener {

    private final LiveChannel channel;

    SignalListener(LiveChannel channel) {
        this.channel = channel;
    }

    @Async
    @TransactionalEventListener
    void on(OfferReceived event) {
        channel.send(event.recipientId(), Signal.OFFER_RECEIVED);
    }

    @Async
    @TransactionalEventListener
    void on(OfferAccepted event) {
        channel.send(event.proposerId(), Signal.OFFER_ACCEPTED);
    }

    @Async
    @TransactionalEventListener
    void on(OfferClosed event) {
        channel.send(event.driverId(), Signal.OFFER_CLOSED);
        channel.send(event.passengerId(), Signal.OFFER_CLOSED);
    }

    @Async
    @TransactionalEventListener
    void on(BookingCancelled event) {
        channel.send(event.counterpartId(), Signal.BOOKING_CANCELLED);
    }

    @Async
    @TransactionalEventListener
    void on(BookingProgressed event) {
        channel.send(event.passengerId(), Signal.BOOKING_UPDATED);
    }

    @Async
    @TransactionalEventListener
    void on(DriverDeparted event) {
        channel.send(event.passengerId(), Signal.DRIVER_DEPARTED);
    }

    @Async
    @EventListener
    void on(PassengerFound event) {
        channel.send(event.driverId(), Signal.PASSENGER_FOUND);
    }

    /** Qidiruv tranzaksiyadan tashqarida, saqlangan safar ustida ishlaydi. */
    @Async
    @EventListener
    void on(MatchFound event) {
        channel.send(event.passengerId(), Signal.MATCH_FOUND);
    }
}
