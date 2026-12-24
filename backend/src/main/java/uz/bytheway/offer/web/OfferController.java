package uz.bytheway.offer.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.offer.application.OfferQueryService;
import uz.bytheway.offer.application.OfferService;
import uz.bytheway.offer.application.OfferView;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;
import uz.bytheway.shared.web.RequestLimit;
import uz.bytheway.trip.DriverPlace;

@RestController
@RequestMapping("/api/v1/offers")
class OfferController {

    private final OfferService service;
    private final OfferQueryService queries;

    OfferController(OfferService service, OfferQueryService queries) {
        this.service = service;
        this.queries = queries;
    }

    @GetMapping
    PageResponse<OfferView> list(
            @CurrentUserId UUID userId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        PageRequest paging = PageRequest.of(page, size);
        return PageResponse.from(queries.list(userId, paging));
    }

    @GetMapping(params = "rideRequestId")
    PageResponse<OfferView> listForRequest(
            @CurrentUserId UUID userId,
            @RequestParam UUID rideRequestId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(
                queries.listForRequest(userId, rideRequestId, PageRequest.of(page, size)));
    }

    @GetMapping(params = {"tripId", "!rideRequestId"})
    PageResponse<OfferView> listForTrip(
            @CurrentUserId UUID userId,
            @RequestParam UUID tripId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(queries.listForTrip(userId, tripId, PageRequest.of(page, size)));
    }

    @GetMapping("/{id}/driver-place")
    DriverPlace driverPlace(@CurrentUserId UUID passengerId, @PathVariable UUID id) {
        return queries.findDriverPlace(passengerId, id);
    }

    @RequestLimit(RequestLimit.Action.OFFER)
    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    OfferCreated propose(@CurrentUserId UUID userId, @Valid @RequestBody ProposeRequest request) {
        return new OfferCreated(
                service.propose(
                        userId,
                        request.tripId(),
                        request.rideRequestId(),
                        request.pricePerPerson()));
    }

    @RequestLimit(RequestLimit.Action.OFFER)
    @PostMapping("/{id}/counter")
    @ResponseStatus(HttpStatus.CREATED)
    OfferCreated counter(
            @CurrentUserId UUID userId,
            @PathVariable UUID id,
            @Valid @RequestBody CounterRequest request) {
        return new OfferCreated(service.counter(userId, id, request.pricePerPerson()));
    }

    @PostMapping("/{id}/accept")
    OfferAccepted accept(@CurrentUserId UUID userId, @PathVariable UUID id) {
        return new OfferAccepted(service.accept(userId, id));
    }

    @PostMapping("/{id}/reject")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void reject(@CurrentUserId UUID userId, @PathVariable UUID id) {
        service.reject(userId, id);
    }

    @PostMapping("/{id}/cancel")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void cancel(@CurrentUserId UUID userId, @PathVariable UUID id) {
        service.withdraw(userId, id);
    }

    record ProposeRequest(
            @NotNull UUID tripId,
            @NotNull UUID rideRequestId,
            @NotNull @PositiveOrZero Long pricePerPerson) {}

    record CounterRequest(@NotNull @PositiveOrZero Long pricePerPerson) {}

    record OfferCreated(UUID id) {}

    record OfferAccepted(UUID bookingId) {}
}
