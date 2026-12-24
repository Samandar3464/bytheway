package uz.bytheway.booking.web;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.UUID;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.booking.application.BookingOversightService;
import uz.bytheway.booking.application.BookingOversightService.Filter;
import uz.bytheway.booking.application.BookingOversightService.OverseenBooking;
import uz.bytheway.booking.domain.BookingStatus;
import uz.bytheway.shared.web.NewestFirst;
import uz.bytheway.shared.web.PageResponse;

/** ADMIN huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/bookings")
class BookingOversightController {

    private final BookingOversightService service;

    BookingOversightController(BookingOversightService service) {
        this.service = service;
    }

    @GetMapping
    PageResponse<OverseenBooking> list(
            @RequestParam(required = false) BookingStatus status,
            @RequestParam(required = false) UUID tripId,
            @RequestParam(required = false) UUID userId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(
                service.list(new Filter(status, tripId, userId), NewestFirst.page(page, size)));
    }

    @GetMapping("/{id}")
    OverseenBooking get(@PathVariable UUID id) {
        return service.get(id);
    }
}
