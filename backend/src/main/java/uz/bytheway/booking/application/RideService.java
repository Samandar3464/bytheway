package uz.bytheway.booking.application;

import java.time.Clock;
import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.booking.BookingProgressed;
import uz.bytheway.booking.DriverDeparted;
import uz.bytheway.booking.domain.Booking;
import uz.bytheway.booking.domain.BookingRepository;
import uz.bytheway.booking.domain.BookingStatus;
import uz.bytheway.shared.AppSettings;
import uz.bytheway.shared.AppSettings.Setting;
import uz.bytheway.trip.TripApi;
import uz.bytheway.trip.TripCompleted;
import uz.bytheway.trip.TripStarted;

/** Yo'ldagi safarda haydovchi qo'yadigan belgilar. Avval safar, keyin kelishuv qulflanadi. */
@Service
public class RideService {

    private final BookingRepository bookings;
    private final TripApi trips;
    private final AppSettings settings;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    RideService(
            BookingRepository bookings,
            TripApi trips,
            AppSettings settings,
            ApplicationEventPublisher events,
            Clock clock) {
        this.bookings = bookings;
        this.trips = trips;
        this.settings = settings;
        this.events = events;
        this.clock = clock;
    }

    @Transactional
    public void pickUp(UUID driverId, UUID bookingId) {
        Booking booking = lockOnTheWay(driverId, bookingId);
        booking.pickUp();
        announce(booking);
    }

    @Transactional
    public void dropOff(UUID driverId, UUID bookingId) {
        Booking booking = lockOnTheWay(driverId, bookingId);
        booking.dropOff();
        announce(booking);
    }

    @Transactional
    public void markNoShow(UUID driverId, UUID bookingId) {
        Booking booking = lockOnTheWay(driverId, bookingId);
        booking.markNoShow(clock.instant(), settings.minutes(Setting.NO_SHOW_WAIT_MINUTES));
        announce(booking);
    }

    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void on(TripStarted event) {
        bookings.lockByTrip(event.tripId(), BookingStatus.ACCEPTED)
                .forEach(booking ->
                        events.publishEvent(
                                new DriverDeparted(
                                        booking.id(), booking.counterpartOf(booking.driverId()))));
    }

    /** Mashinada yoki yo'lda kutib turgan yo'lovchi bo'lsa, safar yakunlanmaydi. */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void on(TripCompleted event) {
        if (bookings.countUnfinished(event.tripId()) > 0) {
            throw BookingErrors.passengersLeft();
        }
    }

    private Booking lockOnTheWay(UUID driverId, UUID bookingId) {
        UUID tripId = bookings.findTripId(bookingId, driverId).orElseThrow(BookingErrors::notFound);
        if (!trips.lockOpen(tripId).onTheWay()) {
            throw BookingErrors.tripNotStarted();
        }
        return bookings.lock(bookingId).orElseThrow(BookingErrors::notFound);
    }

    private void announce(Booking booking) {
        events.publishEvent(
                new BookingProgressed(booking.id(), booking.counterpartOf(booking.driverId())));
    }
}
