package uz.bytheway.riderequest.web;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.UUID;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.riderequest.application.RideRequestOversightService;
import uz.bytheway.riderequest.application.RideRequestOversightService.OverseenRequest;
import uz.bytheway.riderequest.domain.RideRequestStatus;
import uz.bytheway.shared.web.NewestFirst;
import uz.bytheway.shared.web.PageResponse;

/** ADMIN huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/ride-requests")
class RideRequestOversightController {

    private final RideRequestOversightService service;

    RideRequestOversightController(RideRequestOversightService service) {
        this.service = service;
    }

    @GetMapping
    PageResponse<OverseenRequest> list(
            @RequestParam(required = false) RideRequestStatus status,
            @RequestParam(required = false) UUID passengerId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(status, passengerId, NewestFirst.page(page, size)));
    }
}
