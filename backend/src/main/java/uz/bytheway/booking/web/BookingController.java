package uz.bytheway.booking.web;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.booking.application.BookingService;
import uz.bytheway.booking.application.BookingView;
import uz.bytheway.booking.application.RideService;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;

@RestController
@RequestMapping("/api/v1/bookings")
class BookingController {

    private final BookingService service;
    private final RideService rides;

    BookingController(BookingService service, RideService rides) {
        this.service = service;
        this.rides = rides;
    }

    @GetMapping
    PageResponse<BookingView> list(
            @CurrentUserId UUID userId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(userId, PageRequest.of(page, size)));
    }

    @PostMapping("/{id}/pickup")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void pickUp(@CurrentUserId UUID driverId, @PathVariable UUID id) {
        rides.pickUp(driverId, id);
    }

    @PostMapping("/{id}/dropoff")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void dropOff(@CurrentUserId UUID driverId, @PathVariable UUID id) {
        rides.dropOff(driverId, id);
    }

    @PostMapping("/{id}/no-show")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void noShow(@CurrentUserId UUID driverId, @PathVariable UUID id) {
        rides.markNoShow(driverId, id);
    }

    @PostMapping("/{id}/cancel")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void cancel(@CurrentUserId UUID userId, @PathVariable UUID id) {
        service.cancel(userId, id);
    }
}
