package uz.bytheway.trip.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;
import uz.bytheway.trip.application.SavedRouteService;
import uz.bytheway.trip.application.SavedRouteService.SavedRouteView;

@RestController
@RequestMapping("/api/v1/saved-routes")
class SavedRouteController {

    private final SavedRouteService service;

    SavedRouteController(SavedRouteService service) {
        this.service = service;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    SavedRouteView save(@CurrentUserId UUID driverId, @Valid @RequestBody SaveRequest request) {
        return service.save(
                driverId,
                request.name(),
                request.start(),
                request.end(),
                request.radiusKm(),
                request.pricePerPerson());
    }

    @GetMapping
    PageResponse<SavedRouteView> list(
            @CurrentUserId UUID driverId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(driverId, PageRequest.of(page, size)));
    }

    record SaveRequest(
            @NotBlank @Size(max = 60) String name,
            @NotNull @Valid GeoPoint start,
            @NotNull @Valid GeoPoint end,
            Double radiusKm,
            @NotNull @PositiveOrZero Long pricePerPerson) {}
}
