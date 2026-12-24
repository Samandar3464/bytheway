package uz.bytheway.trip.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.UUID;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.DailyResponse;
import uz.bytheway.shared.web.NewestFirst;
import uz.bytheway.shared.web.PageResponse;
import uz.bytheway.shared.web.ReasonRequest;
import uz.bytheway.trip.application.TripOversightService;
import uz.bytheway.trip.application.TripOversightService.OverseenTrip;
import uz.bytheway.trip.application.TripService;
import uz.bytheway.trip.application.TripView;
import uz.bytheway.trip.domain.TripStatus;

/** Administrator huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/trips")
class TripOversightController {

    private final TripOversightService service;
    private final TripService trips;

    TripOversightController(TripOversightService service, TripService trips) {
        this.service = service;
        this.trips = trips;
    }

    @GetMapping
    PageResponse<OverseenTrip> list(
            @RequestParam(required = false) TripStatus status,
            @RequestParam(required = false) UUID driverId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(status, driverId, NewestFirst.page(page, size)));
    }

    @GetMapping("/daily")
    DailyResponse daily(@RequestParam @Min(1) @Max(30) int days) {
        return new DailyResponse(service.daily(days));
    }

    @GetMapping("/{id}")
    OverseenTrip get(@PathVariable UUID id) {
        return service.get(id);
    }

    @PostMapping("/{id}/cancel")
    TripView cancel(
            @CurrentUserId UUID adminId,
            @PathVariable UUID id,
            @Valid @RequestBody ReasonRequest request) {
        return trips.cancelByAdmin(adminId, id, request.reason());
    }
}
