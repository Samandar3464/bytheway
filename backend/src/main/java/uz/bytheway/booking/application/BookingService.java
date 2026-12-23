package uz.bytheway.booking.application;

import java.util.Map;
import java.util.UUID;
import org.springframework.context.event.EventListener;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.booking.domain.Booking;
import uz.bytheway.booking.domain.BookingRepository;
import uz.bytheway.driver.DriverApi;
import uz.bytheway.driver.VehicleSummary;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.trip.TripCancelled;

/** Ikki tomonning o'z kelishuvlari ustidagi amallari. */
@Service
public class BookingService {

    private final BookingRepository bookings;
    private final IdentityApi identity;
    private final DriverApi drivers;

    BookingService(BookingRepository bookings, IdentityApi identity, DriverApi drivers) {
        this.bookings = bookings;
        this.identity = identity;
        this.drivers = drivers;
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
        bookings.lock(bookingId)
                .filter(booking -> booking.involves(userId))
                .orElseThrow(BookingErrors::notFound)
                .cancel();
    }

    /** Safar bilan bir tranzaksiyada: bekor qilingan safarda faol kelishuv qolmasligi kerak. */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void cancelAll(TripCancelled event) {
        bookings.lockAccepted(event.tripId()).forEach(Booking::cancel);
    }
}
