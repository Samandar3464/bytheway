package uz.bytheway.riderequest.web;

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
import uz.bytheway.riderequest.application.RideRequestOversightService;
import uz.bytheway.riderequest.application.RideRequestOversightService.OverseenRequest;
import uz.bytheway.riderequest.application.RideRequestService;
import uz.bytheway.riderequest.application.RideRequestView;
import uz.bytheway.riderequest.domain.RideRequestStatus;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.DailyResponse;
import uz.bytheway.shared.web.NewestFirst;
import uz.bytheway.shared.web.PageResponse;
import uz.bytheway.shared.web.ReasonRequest;

/** Administrator huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/ride-requests")
class RideRequestOversightController {

    private final RideRequestOversightService service;
    private final RideRequestService requests;

    RideRequestOversightController(
            RideRequestOversightService service, RideRequestService requests) {
        this.service = service;
        this.requests = requests;
    }

    @GetMapping
    PageResponse<OverseenRequest> list(
            @RequestParam(required = false) RideRequestStatus status,
            @RequestParam(required = false) UUID passengerId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(status, passengerId, NewestFirst.page(page, size)));
    }

    @GetMapping("/daily")
    DailyResponse daily(@RequestParam @Min(1) @Max(30) int days) {
        return new DailyResponse(service.daily(days));
    }

    @GetMapping("/{id}")
    OverseenRequest get(@PathVariable UUID id) {
        return service.get(id);
    }

    @PostMapping("/{id}/cancel")
    RideRequestView cancel(
            @CurrentUserId UUID adminId,
            @PathVariable UUID id,
            @Valid @RequestBody ReasonRequest request) {
        return requests.cancelByAdmin(adminId, id, request.reason());
    }
}
