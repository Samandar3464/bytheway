package uz.bytheway.trip.application;

import java.time.Clock;
import java.time.Instant;
import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.event.EventListener;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.driver.DriverApi;
import uz.bytheway.driver.DriverRevoked;
import uz.bytheway.driver.VehicleSummary;
import uz.bytheway.identity.UserBlocked;
import uz.bytheway.shared.AdminActed;
import uz.bytheway.shared.AdminAction;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.DepartureTime;
import uz.bytheway.trip.TripCancelled;
import uz.bytheway.trip.TripCancelledByAdmin;
import uz.bytheway.trip.TripCompleted;
import uz.bytheway.trip.TripPublished;
import uz.bytheway.trip.TripStarted;
import uz.bytheway.trip.domain.PlannedRoute;
import uz.bytheway.trip.domain.Trip;
import uz.bytheway.trip.domain.TripRepository;
import uz.bytheway.trip.domain.TripStatus;
import uz.bytheway.trip.domain.TripTerms;

/** Haydovchining o'z e'lonlari ustidagi amallari. */
@Service
public class TripService {

    private final TripRepository trips;
    private final DriverApi drivers;
    private final RoutePlanner routePlanner;
    private final TripPositions positions;
    private final DriverRadius radius;
    private final TripProperties properties;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    TripService(
            TripRepository trips,
            DriverApi drivers,
            RoutePlanner routePlanner,
            TripPositions positions,
            DriverRadius radius,
            TripProperties properties,
            ApplicationEventPublisher events,
            Clock clock) {
        this.trips = trips;
        this.drivers = drivers;
        this.routePlanner = routePlanner;
        this.positions = positions;
        this.radius = radius;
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
                        radius.meters(command.radiusKm()),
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
        Trip trip = lockOwn(driverId, tripId);
        cancel(trip, false);
        return TripView.from(trip);
    }

    /** Bloklash bilan bir tranzaksiyada: bloklangan haydovchining safari qidiruvda qolmaydi. */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void cancelAll(UserBlocked event) {
        trips.lockOpen(event.userId()).forEach(trip -> cancel(trip, true));
    }

    /** Ruxsatni qaytarib olish bilan bir tranzaksiyada. */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void cancelAll(DriverRevoked event) {
        trips.lockOpen(event.driverId()).forEach(trip -> cancel(trip, true));
    }

    /** Mashinada yo'lovchi bo'lsa, haydovchining o'zi kabi administrator ham bekor qilolmaydi. */
    @Transactional
    public TripView cancelByAdmin(UUID adminId, UUID tripId, String reason) {
        Trip trip = trips.lock(tripId).orElseThrow(TripErrors::notFound);
        cancel(trip, false);
        events.publishEvent(new TripCancelledByAdmin(tripId, trip.driverId()));
        events.publishEvent(
                new AdminActed(
                        adminId, AdminAction.TRIP_CANCELLED, tripId, trip.driverId(), reason));
        return TripView.from(trip);
    }

    private void cancel(Trip trip, boolean driverSuspended) {
        trip.cancel();
        positions.remove(trip.id());
        events.publishEvent(new TripCancelled(trip.id(), driverSuspended));
    }

    @Transactional
    public TripView start(UUID driverId, UUID tripId) {
        Trip trip = lockOwn(driverId, tripId);
        if (trips.existsByDriverIdAndStatusAndIdNot(driverId, TripStatus.ACTIVE, tripId)) {
            throw TripErrors.anotherActive();
        }
        trip.depart();
        positions.start(tripId, clock.instant());
        events.publishEvent(new TripStarted(tripId));
        return TripView.from(trip);
    }

    @Transactional
    public TripView complete(UUID driverId, UUID tripId) {
        Trip trip = lockOwn(driverId, tripId);
        trip.complete();
        positions.remove(tripId);
        events.publishEvent(new TripCompleted(tripId));
        return TripView.from(trip);
    }

    private Trip lockOwn(UUID driverId, UUID tripId) {
        return trips.lock(tripId)
                .filter(found -> found.driverId().equals(driverId))
                .orElseThrow(TripErrors::notFound);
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
