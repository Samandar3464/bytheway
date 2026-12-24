package uz.bytheway.tracking.application;

import java.time.Clock;
import java.time.Duration;
import java.util.UUID;
import org.springframework.stereotype.Service;
import uz.bytheway.booking.AwaitedPickup;
import uz.bytheway.booking.BookingApi;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.TripApi;
import uz.bytheway.trip.TripProgress;

/** Haydovchi joylashuvini qabul qiladi va kelishgan yo'lovchiga yaqinlashishini aytadi. */
@Service
public class TrackingService {

    /** GPS xatosi va mashina ko'chaning narigi chetida to'xtashi hisobga olingan. */
    private static final int ARRIVED_WITHIN_METERS = 150;

    private final TripApi trips;
    private final BookingApi bookings;
    private final Clock clock;

    TrackingService(TripApi trips, BookingApi bookings, Clock clock) {
        this.trips = trips;
        this.bookings = bookings;
        this.clock = clock;
    }

    public void report(UUID driverId, UUID tripId, GeoPoint location) {
        trips.reportLocation(tripId, driverId, location);
    }

    public ApproachView approachTo(UUID passengerId, UUID bookingId) {
        AwaitedPickup pickup = bookings.requireAwaited(bookingId, passengerId);
        return trips.findProgress(pickup.tripId())
                .map(progress -> describe(progress, pickup))
                .orElse(ApproachView.NOT_STARTED);
    }

    private ApproachView describe(TripProgress progress, AwaitedPickup pickup) {
        int straightMeters = progress.location().metersTo(pickup.location());
        if (straightMeters <= ARRIVED_WITHIN_METERS) {
            return new ApproachView(
                    ApproachView.State.ARRIVED, 0, 0, progress.location(), progress.updatedAt());
        }
        // Yo'ldan chiqqan yoki o'tib ketgan haydovchi marshrut bo'yicha yaqin ko'rinadi
        int metersLeft = Math.max(straightMeters, progress.metersTo(pickup.routePosition()));
        Duration left = Duration.between(clock.instant(), progress.arrivalAfter(metersLeft));
        return new ApproachView(
                ApproachView.State.ON_THE_WAY,
                metersLeft,
                minutesUp(left),
                progress.location(),
                progress.updatedAt());
    }

    /** Kutayotgan odamga "0 daqiqa" demaslik uchun yuqoriga yaxlitlanadi. */
    private static int minutesUp(Duration left) {
        return (int) Math.max(1, Math.ceilDiv(left.toSeconds(), 60));
    }
}
