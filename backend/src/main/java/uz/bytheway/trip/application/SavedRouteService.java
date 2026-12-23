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
    private final TripProperties properties;
    private final Clock clock;

    SavedRouteService(SavedRouteRepository routes, TripProperties properties, Clock clock) {
        this.routes = routes;
        this.properties = properties;
        this.clock = clock;
    }

    @Transactional
    public SavedRouteView save(
            UUID driverId,
            String name,
            GeoPoint start,
            GeoPoint end,
            Double radiusKm,
            long pricePerPerson) {
        int radiusMeters = properties.radiusMeters(radiusKm);
        SavedRoute route =
                SavedRoute.create(
                        driverId, name, start, end, radiusMeters, pricePerPerson, clock.instant());
        return SavedRouteView.from(routes.save(route));
    }

    @Transactional(readOnly = true)
    public Page<SavedRouteView> list(UUID driverId, Pageable pageable) {
        return routes.findByDriverIdOrderByCreatedAtDescIdAsc(driverId, pageable)
                .map(SavedRouteView::from);
    }

    public record SavedRouteView(
            UUID id,
            String name,
            GeoPoint start,
            GeoPoint end,
            double radiusKm,
            long pricePerPerson) {

        private static SavedRouteView from(SavedRoute route) {
            return new SavedRouteView(
                    route.getId(),
                    route.name(),
                    route.start(),
                    route.end(),
                    TripProperties.toKm(route.radiusMeters()),
                    route.pricePerPerson());
        }
    }
}
