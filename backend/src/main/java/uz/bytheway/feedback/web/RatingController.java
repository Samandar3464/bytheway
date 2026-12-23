package uz.bytheway.feedback.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.feedback.RatingSummary;
import uz.bytheway.feedback.application.RatingService;
import uz.bytheway.feedback.application.RatingService.GivenRating;
import uz.bytheway.feedback.domain.Rating;
import uz.bytheway.shared.web.CurrentUserId;

@RestController
class RatingController {

    private static final int MAX_BOOKINGS = 100;

    private final RatingService service;

    RatingController(RatingService service) {
        this.service = service;
    }

    @PostMapping("/api/v1/bookings/{id}/rating")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void rate(
            @CurrentUserId UUID userId,
            @PathVariable UUID id,
            @Valid @RequestBody RatingRequest request) {
        service.rate(userId, id, request.score(), request.comment());
    }

    /** Ilova qaysi safarlar hali baholanmaganini shundan biladi. */
    @GetMapping("/api/v1/ratings/given")
    GivenRatings given(
            @CurrentUserId UUID userId,
            @RequestParam @Size(max = MAX_BOOKINGS) List<UUID> bookingIds) {
        return new GivenRatings(service.findGiven(userId, bookingIds));
    }

    /** Foydalanuvchining o'z reytingi (F2). Hali baholanmagan bo'lsa, {@code rating} bo'sh. */
    @GetMapping("/api/v1/ratings/mine")
    OwnRating mine(@CurrentUserId UUID userId) {
        return new OwnRating(service.findRatings(List.of(userId)).get(userId));
    }

    record RatingRequest(
            @NotNull @Min(Rating.MIN_SCORE) @Max(Rating.MAX_SCORE) Integer score,
            @Size(max = Rating.MAX_COMMENT_LENGTH) String comment) {}

    record GivenRatings(List<GivenRating> items) {}

    record OwnRating(RatingSummary rating) {}
}
