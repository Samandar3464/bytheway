package uz.bytheway.mapusage.web;

import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.mapusage.application.MapUsageService;
import uz.bytheway.shared.web.CurrentUserId;

@RestController
@RequestMapping("/api/v1/map-openings")
class MapOpeningController {

    private final MapUsageService service;

    MapOpeningController(MapUsageService service) {
        this.service = service;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void record(@CurrentUserId UUID userId) {
        service.recordOpening(userId);
    }
}
