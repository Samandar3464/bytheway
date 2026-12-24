package uz.bytheway.trip.application;

import java.time.Clock;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.domain.SavedRoute;
import uz.bytheway.trip.domain.SavedRouteRepository;

@Service
public class SavedRouteService {

    private final SavedRouteRepository routes;
    private final DriverRadius radius;
    private final Clock clock;

    SavedRouteService(SavedRouteRepository routes, DriverRadius radius, Clock clock) {
        this.routes = routes;
        this.radius = radius;
        this.clock = clock;
    }

    @Transactional
    public SavedRouteView save(
            UUID driverId,
            String name,
            GeoPoint start,
            GeoPoint end,
            Double radiusKm,
            int seats,
            long pricePerPerson) {
        int radiusMeters = radius.meters(radiusKm);
        SavedRoute route =
                SavedRoute.create(
                        driverId,
                        name,
                        start,
                        end,
                        radiusMeters,
                        seats,
                        pricePerPerson,
                        clock.instant());
        return SavedRouteView.from(routes.save(route));
    }

    @Transactional(readOnly = true)
    public Page<SavedRouteView> list(UUID driverId, Pageable pageable) {
        return routes.findByDriverIdOrderByCreatedAtDescIdAsc(driverId, pageable)
                .map(SavedRouteView::from);
    }

    @Transactional
    public void delete(UUID driverId, UUID routeId) {
        if (routes.deleteByIdAndDriverId(routeId, driverId) == 0) {
            throw TripErrors.savedRouteNotFound();
        }
    }

    public record SavedRouteView(
            UUID id,
            String name,
            GeoPoint start,
            GeoPoint end,
            double radiusKm,
            int seats,
            long pricePerPerson) {

        private static SavedRouteView from(SavedRoute route) {
            return new SavedRouteView(
                    route.getId(),
                    route.name(),
                    route.start(),
                    route.end(),
                    DriverRadius.toKm(route.radiusMeters()),
                    route.seats(),
                    route.pricePerPerson());
        }
    }
}
