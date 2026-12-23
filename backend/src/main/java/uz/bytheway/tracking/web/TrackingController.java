package uz.bytheway.tracking.web;

import jakarta.validation.Valid;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.tracking.application.ApproachView;
import uz.bytheway.tracking.application.TrackingService;

@RestController
class TrackingController {

    private final TrackingService service;

    TrackingController(TrackingService service) {
        this.service = service;
    }

    @PostMapping("/api/v1/trips/{id}/location")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void report(
            @CurrentUserId UUID driverId,
            @PathVariable UUID id,
            @Valid @RequestBody GeoPoint location) {
        service.report(driverId, id, location);
    }

    @GetMapping("/api/v1/bookings/{id}/approach")
    ApproachView approach(@CurrentUserId UUID passengerId, @PathVariable UUID id) {
        return service.approachTo(passengerId, id);
    }
}
