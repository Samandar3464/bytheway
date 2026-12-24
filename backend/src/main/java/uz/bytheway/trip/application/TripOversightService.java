package uz.bytheway.trip.application;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.driver.DriverApi;
import uz.bytheway.driver.VehicleSummary;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.shared.OptionalFilter;
import uz.bytheway.shared.RecentDays;
import uz.bytheway.shared.RecentDays.Day;
import uz.bytheway.trip.domain.Trip;
import uz.bytheway.trip.domain.TripRepository;
import uz.bytheway.trip.domain.TripStatus;

/** Administrator hamma haydovchining safarlarini ko'radi (F25). */
@Service
public class TripOversightService {

    private final TripRepository trips;
    private final IdentityApi identity;
    private final DriverApi drivers;
    private final Clock clock;

    TripOversightService(
            TripRepository trips, IdentityApi identity, DriverApi drivers, Clock clock) {
        this.trips = trips;
        this.identity = identity;
        this.drivers = drivers;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public Page<OverseenTrip> list(TripStatus status, UUID driverId, Pageable pageable) {
        Page<Trip> page =
                trips.findAll(
                        Specification.allOf(
                                OptionalFilter.equal("status", status),
                                OptionalFilter.equal("driverId", driverId)),
                        pageable);
        return viewsOf(page);
    }

    @Transactional(readOnly = true)
    public OverseenTrip get(UUID tripId) {
        Trip trip = trips.findById(tripId).orElseThrow(TripErrors::notFound);
        return viewsOf(new PageImpl<>(List.of(trip))).getContent().getFirst();
    }

    /**
     * Bosh sahifadagi grafik uchun kunlik haydovchi e'lonlari, keyin bekor qilingani ham sanaladi
     * (F28).
     */
    @Transactional(readOnly = true)
    public List<Day> daily(int days) {
        RecentDays recent = RecentDays.last(days, clock);
        return recent.fill(trips.countByDay(RecentDays.ZONE, recent.start()));
    }

    private Page<OverseenTrip> viewsOf(Page<Trip> page) {
        List<UUID> driverIds = page.stream().map(Trip::driverId).distinct().toList();
        Map<UUID, UserSummary> users = identity.findUsers(driverIds);
        Map<UUID, VehicleSummary> vehicles = drivers.findVehicles(driverIds);
        return page.map(trip ->
                new OverseenTrip(
                        TripView.from(trip),
                        users.get(trip.driverId()),
                        vehicles.get(trip.driverId()),
                        trip.createdAt()));
    }

    /**
     * @param vehicle haydovchining hozirgi mashinasi
     */
    public record OverseenTrip(
            TripView trip, UserSummary driver, VehicleSummary vehicle, Instant createdAt) {}
}
