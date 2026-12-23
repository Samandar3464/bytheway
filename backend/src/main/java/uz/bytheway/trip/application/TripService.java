package uz.bytheway.trip.application;

import java.time.Clock;
import java.time.Instant;
import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.driver.DriverApi;
import uz.bytheway.driver.VehicleSummary;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.DepartureTime;
import uz.bytheway.trip.TripCancelled;
import uz.bytheway.trip.TripPublished;
import uz.bytheway.trip.domain.PlannedRoute;
import uz.bytheway.trip.domain.Trip;
import uz.bytheway.trip.domain.TripRepository;
import uz.bytheway.trip.domain.TripTerms;

/** Haydovchining o'z e'lonlari ustidagi amallari. */
@Service
public class TripService {

    private final TripRepository trips;
    private final DriverApi drivers;
    private final RoutePlanner routePlanner;
    private final TripProperties properties;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    TripService(
            TripRepository trips,
            DriverApi drivers,
            RoutePlanner routePlanner,
            TripProperties properties,
            ApplicationEventPublisher events,
            Clock clock) {
        this.trips = trips;
        this.drivers = drivers;
        this.routePlanner = routePlanner;
        this.properties = properties;
        this.events = events;
        this.clock = clock;
    }

    /** Tranzaksiya ataylab ochilmagan: marshrut hisobi tashqi HTTP so'rov. */
    public TripView publish(UUID driverId, PublishTrip command) {
        Instant now = clock.instant();
        VehicleSummary vehicle = drivers.requireCanPublish(driverId);
        requireFits(command.seats(), vehicle);
        DepartureTime.requireNotPast(command.departAt(), now);
        TripTerms terms =
                new TripTerms(
                        command.departAt(),
                        command.seats(),
                        properties.radiusMeters(command.radiusKm()),
                        command.pricePerPerson());

        PlannedRoute freeFlow = routePlanner.plan(command.start(), command.end());
        PlannedRoute route =
                new PlannedRoute(
                        freeFlow.path(),
                        freeFlow.distanceMeters(),
                        properties.traffic().adjust(freeFlow.duration(), command.departAt()));
        Trip trip =
                Trip.publish(
                        driverId, vehicle.id(), command.start(), command.end(), route, terms, now);
        Trip published = trips.save(trip);
        events.publishEvent(new TripPublished(published.id(), driverId));
        return TripView.from(published);
    }

    @Transactional(readOnly = true)
    public Page<TripView> list(UUID driverId, Pageable pageable) {
        return trips.findByDriverIdOrderByDepartAtDescIdAsc(driverId, pageable).map(TripView::from);
    }

    @Transactional
    public TripView cancel(UUID driverId, UUID tripId) {
        Trip trip =
                trips.lock(tripId)
                        .filter(found -> found.driverId().equals(driverId))
                        .orElseThrow(TripErrors::notFound);
        trip.cancel();
        events.publishEvent(new TripCancelled(tripId));
        return TripView.from(trip);
    }

    private static void requireFits(int seats, VehicleSummary vehicle) {
        if (seats > vehicle.seats()) {
            throw new BusinessException(
                    BusinessException.Kind.INVALID,
                    "SEATS_EXCEED_VEHICLE",
                    "Mashinada bundan kam yo'lovchi o'rni bor");
        }
    }
}
