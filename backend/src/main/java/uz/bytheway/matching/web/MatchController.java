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
import uz.bytheway.matching.application.MatchedDriverPlace;
import uz.bytheway.matching.application.MatchingService;
import uz.bytheway.matching.application.PassengerMatchView;
import uz.bytheway.matching.application.PassengerMatchingService;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;
import uz.bytheway.shared.web.RequestLimit;

@RestController
class MatchController {

    private final MatchingService service;
    private final PassengerMatchingService passengers;

    MatchController(MatchingService service, PassengerMatchingService passengers) {
        this.service = service;
        this.passengers = passengers;
    }

    @RequestLimit(RequestLimit.Action.SEARCH)
    @GetMapping("/api/v1/ride-requests/{id}/matches")
    PageResponse<MatchView> tripsFor(
            @CurrentUserId UUID passengerId,
            @PathVariable UUID id,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.findTrips(passengerId, id, PageRequest.of(page, size)));
    }

    @GetMapping("/api/v1/ride-requests/{id}/matches/{tripId}/driver-place")
    MatchedDriverPlace driverPlace(
            @CurrentUserId UUID passengerId, @PathVariable UUID id, @PathVariable UUID tripId) {
        return service.findDriverPlace(passengerId, id, tripId);
    }

    /** Sahifa kichikroq: har yo'lovchi uchun qo'shimcha yo'l OSRM'da hisoblanadi. */
    @RequestLimit(RequestLimit.Action.SEARCH)
    @GetMapping("/api/v1/trips/{id}/matches")
    PageResponse<PassengerMatchView> passengersFor(
            @CurrentUserId UUID driverId,
            @PathVariable UUID id,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(40) int size) {
        return PageResponse.from(
                passengers.findPassengers(driverId, id, PageRequest.of(page, size)));
    }
}
