package uz.bytheway.riderequest.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.riderequest.application.RideRequestService;
import uz.bytheway.riderequest.application.RideRequestView;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;
import uz.bytheway.shared.web.RequestLimit;

@RestController
@RequestMapping("/api/v1/ride-requests")
class RideRequestController {

    private final RideRequestService service;

    RideRequestController(RideRequestService service) {
        this.service = service;
    }

    @RequestLimit(RequestLimit.Action.LISTING)
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    RideRequestView open(@CurrentUserId UUID passengerId, @Valid @RequestBody OpenRequest request) {
        return service.open(
                passengerId,
                request.pickup(),
                request.dropoff(),
                request.departAt(),
                request.partySize(),
                request.pricePerPerson());
    }

    @GetMapping
    PageResponse<RideRequestView> list(
            @CurrentUserId UUID passengerId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(passengerId, PageRequest.of(page, size)));
    }

    @RequestLimit(RequestLimit.Action.LISTING)
    @PutMapping("/{id}/route")
    RideRequestView move(
            @CurrentUserId UUID passengerId,
            @PathVariable UUID id,
            @Valid @RequestBody RouteRequest request) {
        return service.move(passengerId, id, request.pickup(), request.dropoff());
    }

    @RequestLimit(RequestLimit.Action.LISTING)
    @PostMapping("/{id}/extend")
    RideRequestView extend(
            @CurrentUserId UUID passengerId,
            @PathVariable UUID id,
            @Valid @RequestBody ExtendRequest request) {
        return service.extend(passengerId, id, Duration.ofMinutes(request.minutes()));
    }

    @PostMapping("/{id}/cancel")
    RideRequestView cancel(@CurrentUserId UUID passengerId, @PathVariable UUID id) {
        return service.cancel(passengerId, id);
    }

    record RouteRequest(@NotNull @Valid GeoPoint pickup, @NotNull @Valid GeoPoint dropoff) {}

    record ExtendRequest(@NotNull @Min(5) @Max(120) Integer minutes) {}

    record OpenRequest(
            @NotNull @Valid GeoPoint pickup,
            @NotNull @Valid GeoPoint dropoff,
            @NotNull Instant departAt,
            @NotNull @Min(1) @Max(8) Integer partySize,
            @NotNull @PositiveOrZero Long pricePerPerson) {}
}
