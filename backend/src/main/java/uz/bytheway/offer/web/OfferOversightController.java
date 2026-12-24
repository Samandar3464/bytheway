package uz.bytheway.offer.web;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.UUID;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.offer.application.OfferOversightService;
import uz.bytheway.offer.application.OfferOversightService.OverseenOffer;
import uz.bytheway.shared.web.NewestFirst;
import uz.bytheway.shared.web.PageResponse;

/** ADMIN huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/offers")
class OfferOversightController {

    private final OfferOversightService service;

    OfferOversightController(OfferOversightService service) {
        this.service = service;
    }

    @GetMapping
    PageResponse<OverseenOffer> list(
            @RequestParam(required = false) UUID tripId,
            @RequestParam(required = false) UUID rideRequestId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(tripId, rideRequestId, NewestFirst.page(page, size)));
    }
}
