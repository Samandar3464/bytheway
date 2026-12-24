package uz.bytheway.booking.application;

import java.time.Clock;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.function.Function;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.booking.AwaitedPickup;
import uz.bytheway.booking.BookingApi;
import uz.bytheway.booking.NewBooking;
import uz.bytheway.booking.SeatPlan;
import uz.bytheway.booking.SeatPlan.Seating;
import uz.bytheway.booking.domain.Booking;
import uz.bytheway.booking.domain.BookingRepository;
import uz.bytheway.booking.domain.BookingStatus;

@Service
class BookingGateway implements BookingApi {

    private final BookingRepository bookings;
    private final Clock clock;

    BookingGateway(BookingRepository bookings, Clock clock) {
        this.bookings = bookings;
        this.clock = clock;
    }

    @Override
    @Transactional(propagation = Propagation.MANDATORY)
    public UUID book(NewBooking booking) {
        return bookings.save(Booking.confirm(booking, clock.instant())).id();
    }

    @Override
    @Transactional(readOnly = true)
    public UUID requireByOffer(UUID offerId) {
        return bookings.findByOfferId(offerId)
                .map(Booking::id)
                .orElseThrow(BookingErrors::notFound);
    }

    @Override
    @Transactional(readOnly = true)
    public AwaitedPickup requireAwaited(UUID bookingId, UUID passengerId) {
        Booking booking =
                bookings.findById(bookingId)
                        .filter(found -> found.counterpartOf(found.driverId()).equals(passengerId))
                        .orElseThrow(BookingErrors::notFound);
        if (booking.status() != BookingStatus.ACCEPTED) {
            throw BookingErrors.notAwaiting();
        }
        return new AwaitedPickup(booking.tripId(), booking.pickup(), booking.segment().start());
    }

    @Override
    @Transactional(readOnly = true)
    public UUID requireCounterpart(UUID bookingId, UUID userId) {
        return findOwn(bookingId, userId).counterpartOf(userId);
    }

    @Override
    @Transactional(readOnly = true)
    public UUID requireCompanion(UUID bookingId, UUID userId) {
        Booking booking = findOwn(bookingId, userId);
        if (booking.status() != BookingStatus.COMPLETED) {
            throw BookingErrors.notCompleted();
        }
        return booking.counterpartOf(userId);
    }

    @Override
    @Transactional(readOnly = true)
    public Map<UUID, SeatPlan> seatPlans(Collection<UUID> tripIds) {
        Map<UUID, List<Seating>> seatings =
                bookings.findByTripIdInAndStatusIn(tripIds, BookingStatus.HOLDING_SEAT).stream()
                        .collect(
                                Collectors.groupingBy(
                                        Booking::tripId,
                                        Collectors.mapping(
                                                BookingGateway::seatingOf, Collectors.toList())));
        return tripIds.stream()
                .distinct()
                .collect(
                        Collectors.toMap(
                                Function.identity(),
                                id -> new SeatPlan(seatings.getOrDefault(id, List.of()))));
    }

    private Booking findOwn(UUID bookingId, UUID userId) {
        return bookings.findById(bookingId)
                .filter(found -> found.involves(userId))
                .orElseThrow(BookingErrors::notFound);
    }

    private static Seating seatingOf(Booking booking) {
        return new Seating(booking.segment(), booking.partySize());
    }
}
