package uz.bytheway.booking.application;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Stream;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.booking.domain.Booking;
import uz.bytheway.booking.domain.BookingRepository;
import uz.bytheway.booking.domain.BookingStatus;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.shared.OptionalFilter;
import uz.bytheway.shared.RecentDays;
import uz.bytheway.shared.RecentDays.Day;

/** Administrator hamma kelishuvlarni ko'radi (F25). */
@Service
public class BookingOversightService {

    private final BookingRepository bookings;
    private final IdentityApi identity;
    private final Clock clock;

    BookingOversightService(BookingRepository bookings, IdentityApi identity, Clock clock) {
        this.bookings = bookings;
        this.identity = identity;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public Page<OverseenBooking> list(Filter filter, Pageable pageable) {
        return viewsOf(
                bookings.findAll(
                        Specification.allOf(
                                OptionalFilter.equal("status", filter.status()),
                                OptionalFilter.equal("tripId", filter.tripId()),
                                participant(filter.userId())),
                        pageable));
    }

    @Transactional(readOnly = true)
    public OverseenBooking get(UUID bookingId) {
        Booking booking = bookings.findById(bookingId).orElseThrow(BookingErrors::notFound);
        return viewsOf(new PageImpl<>(List.of(booking))).getContent().getFirst();
    }

    private static Specification<Booking> participant(UUID userId) {
        return userId == null
                ? Specification.unrestricted()
                : Specification.anyOf(
                        OptionalFilter.equal("driverId", userId),
                        OptionalFilter.equal("passengerId", userId));
    }

    /**
     * Bosh sahifadagi grafik uchun kunlik kelishuvlar, keyin bekor qilingani ham sanaladi (F28).
     */
    @Transactional(readOnly = true)
    public List<Day> daily(int days) {
        RecentDays recent = RecentDays.last(days, clock);
        return recent.fill(bookings.countByDay(RecentDays.ZONE, recent.start()));
    }

    private Page<OverseenBooking> viewsOf(Page<Booking> page) {
        Map<UUID, UserSummary> users =
                identity.findUsers(
                        page.stream()
                                .flatMap(found -> Stream.of(found.driverId(), found.passengerId()))
                                .distinct()
                                .toList());
        return page.map(booking ->
                OverseenBooking.of(
                        booking, users.get(booking.driverId()), users.get(booking.passengerId())));
    }

    /**
     * @param userId haydovchi yoki yo'lovchi sifatida qatnashgan odam
     */
    public record Filter(BookingStatus status, UUID tripId, UUID userId) {}

    public record OverseenBooking(
            UUID id,
            BookingStatus status,
            UUID tripId,
            UUID rideRequestId,
            UserSummary driver,
            UserSummary passenger,
            long pricePerPerson,
            int partySize,
            GeoPoint pickup,
            GeoPoint dropoff,
            Instant pickupAt,
            Instant createdAt) {

        static OverseenBooking of(Booking booking, UserSummary driver, UserSummary passenger) {
            return new OverseenBooking(
                    booking.id(),
                    booking.status(),
                    booking.tripId(),
                    booking.rideRequestId(),
                    driver,
                    passenger,
                    booking.pricePerPerson(),
                    booking.partySize(),
                    booking.pickup(),
                    booking.dropoff(),
                    booking.pickupAt(),
                    booking.createdAt());
        }
    }
}
