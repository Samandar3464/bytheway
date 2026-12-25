package uz.bytheway.booking.application;

import java.util.Map;
import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.event.EventListener;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.booking.BookingCancelled;
import uz.bytheway.booking.PassengerReleased;
import uz.bytheway.booking.domain.Booking;
import uz.bytheway.booking.domain.BookingRepository;
import uz.bytheway.booking.domain.BookingStatus;
import uz.bytheway.driver.DriverApi;
import uz.bytheway.driver.VehicleSummary;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserBlocked;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.shared.AdminActed;
import uz.bytheway.shared.AdminAction;
import uz.bytheway.trip.TripCancelled;

/** Ikki tomonning o'z kelishuvlari ustidagi amallari. */
@Service
public class BookingService {

    private final BookingRepository bookings;
    private final IdentityApi identity;
    private final DriverApi drivers;
    private final ApplicationEventPublisher events;

    BookingService(
            BookingRepository bookings,
            IdentityApi identity,
            DriverApi drivers,
            ApplicationEventPublisher events) {
        this.bookings = bookings;
        this.identity = identity;
        this.drivers = drivers;
        this.events = events;
    }

    @Transactional(readOnly = true)
    public Page<BookingView> list(UUID userId, Pageable pageable) {
        Page<Booking> page = bookings.findByParticipant(userId, pageable);
        Map<UUID, UserSummary> users =
                identity.findUsers(
                        page.stream()
                                .map(booking -> booking.counterpartOf(userId))
                                .distinct()
                                .toList());
        Map<UUID, VehicleSummary> vehicles =
                drivers.findVehicles(page.stream().map(Booking::driverId).distinct().toList());
        return page.map(booking ->
                BookingView.of(
                        booking,
                        userId,
                        users.get(booking.counterpartOf(userId)),
                        vehicles.get(booking.driverId())));
    }

    @Transactional
    public void cancel(UUID userId, UUID bookingId) {
        Booking booking =
                bookings.lock(bookingId)
                        .filter(found -> found.involves(userId))
                        .orElseThrow(BookingErrors::notFound);
        cancel(booking, userId);
        if (booking.driverId().equals(userId)) {
            release(booking);
        }
    }

    /** Ikki tomon ham bekor qilmagan, shuning uchun ikkalasiga ham aytiladi. */
    @Transactional
    public void cancelByAdmin(UUID adminId, UUID bookingId, String reason) {
        Booking booking = bookings.lock(bookingId).orElseThrow(BookingErrors::notFound);
        cancel(booking, booking.driverId());
        events.publishEvent(new BookingCancelled(bookingId, booking.driverId()));
        events.publishEvent(
                new AdminActed(adminId, AdminAction.BOOKING_CANCELLED, bookingId, null, reason));
    }

    /** Safar bilan bir tranzaksiyada: bekor qilingan safarda faol kelishuv qolmasligi kerak. */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void cancelAll(TripCancelled event) {
        if (event.driverSuspended()) {
            bookings.lockByTrip(event.tripId(), BookingStatus.PICKED_UP).forEach(Booking::dropOff);
        } else if (bookings.existsByTripIdAndStatus(event.tripId(), BookingStatus.PICKED_UP)) {
            throw BookingErrors.passengerOnBoard();
        }
        bookings.lockByTrip(event.tripId(), BookingStatus.ACCEPTED)
                .forEach(booking -> {
                    cancel(booking, booking.driverId());
                    release(booking);
                });
    }

    /** Haydovchining kelishuvlari safari bilan yopiladi, bu yerda yo'lovchiniki. */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void cancelAwaited(UserBlocked event) {
        bookings.lockAwaited(event.userId()).forEach(booking -> cancel(booking, event.userId()));
    }

    private void cancel(Booking booking, UUID cancelledBy) {
        booking.cancel();
        events.publishEvent(new BookingCancelled(booking.id(), booking.counterpartOf(cancelledBy)));
    }

    private void release(Booking booking) {
        events.publishEvent(new PassengerReleased(booking.rideRequestId(), booking.driverId()));
    }
}
