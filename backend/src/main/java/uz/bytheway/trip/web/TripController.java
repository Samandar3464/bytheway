package uz.bytheway.trip.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import java.time.Instant;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;
import uz.bytheway.shared.web.RequestLimit;
import uz.bytheway.trip.application.PublishTrip;
import uz.bytheway.trip.application.TripService;
import uz.bytheway.trip.application.TripView;

@RestController
@RequestMapping("/api/v1/trips")
class TripController {

    private final TripService service;

    TripController(TripService service) {
        this.service = service;
    }

    @RequestLimit(RequestLimit.Action.LISTING)
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    TripView publish(@CurrentUserId UUID driverId, @Valid @RequestBody PublishRequest request) {
        return service.publish(
                driverId,
                new PublishTrip(
                        request.start(),
                        request.end(),
                        request.departAt(),
                        request.seats(),
                        request.radiusKm(),
                        request.pricePerPerson()));
    }

    @GetMapping
    PageResponse<TripView> list(
            @CurrentUserId UUID driverId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(driverId, PageRequest.of(page, size)));
    }

    @PostMapping("/{id}/start")
    TripView start(@CurrentUserId UUID driverId, @PathVariable UUID id) {
        return service.start(driverId, id);
    }

    @PostMapping("/{id}/complete")
    TripView complete(@CurrentUserId UUID driverId, @PathVariable UUID id) {
        return service.complete(driverId, id);
    }

    @PostMapping("/{id}/cancel")
    TripView cancel(@CurrentUserId UUID driverId, @PathVariable UUID id) {
        return service.cancel(driverId, id);
    }

    record PublishRequest(
            @NotNull @Valid GeoPoint start,
            @NotNull @Valid GeoPoint end,
            @NotNull Instant departAt,
            @NotNull @Min(1) @Max(8) Integer seats,
            Double radiusKm,
            @NotNull @PositiveOrZero Long pricePerPerson) {}
}
