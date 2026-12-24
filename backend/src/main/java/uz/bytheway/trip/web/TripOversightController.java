package uz.bytheway.trip.web;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.UUID;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.shared.web.NewestFirst;
import uz.bytheway.shared.web.PageResponse;
import uz.bytheway.trip.application.TripOversightService;
import uz.bytheway.trip.application.TripOversightService.OverseenTrip;
import uz.bytheway.trip.domain.TripStatus;

/** ADMIN huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/trips")
class TripOversightController {

    private final TripOversightService service;

    TripOversightController(TripOversightService service) {
        this.service = service;
    }

    @GetMapping
    PageResponse<OverseenTrip> list(
            @RequestParam(required = false) TripStatus status,
            @RequestParam(required = false) UUID driverId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(status, driverId, NewestFirst.page(page, size)));
    }
}
