package uz.bytheway.matching.web;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.matching.application.MatchView;
import uz.bytheway.matching.application.MatchingService;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;

@RestController
class MatchController {

    private final MatchingService service;

    MatchController(MatchingService service) {
        this.service = service;
    }

    @GetMapping("/api/v1/ride-requests/{id}/matches")
    PageResponse<MatchView> tripsFor(
            @CurrentUserId UUID passengerId,
            @PathVariable UUID id,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.findTrips(passengerId, id, PageRequest.of(page, size)));
    }
}
