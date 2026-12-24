package uz.bytheway.feedback.web;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.feedback.RatingSummary;
import uz.bytheway.feedback.application.RatingOversightService;
import uz.bytheway.feedback.application.RatingOversightService.OverseenRating;
import uz.bytheway.feedback.domain.Rating;
import uz.bytheway.shared.web.PageResponse;

/** Administrator huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin")
class RatingOversightController {

    private final RatingOversightService service;

    RatingOversightController(RatingOversightService service) {
        this.service = service;
    }

    @GetMapping("/users/{userId}/rating")
    UserRating summary(@PathVariable UUID userId) {
        return new UserRating(service.summarize(userId).orElse(null));
    }

    @GetMapping("/users/{userId}/ratings")
    PageResponse<OverseenRating> list(
            @PathVariable UUID userId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.listReceived(userId, PageRequest.of(page, size)));
    }

    @GetMapping("/ratings")
    PageResponse<OverseenRating> listUpTo(
            @RequestParam(defaultValue = "" + Rating.MAX_SCORE)
                    @Min(Rating.MIN_SCORE)
                    @Max(Rating.MAX_SCORE)
                    int maxScore,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.listUpTo(maxScore, PageRequest.of(page, size)));
    }

    /**
     * @param rating hali baholanmagan bo'lsa, {@code null}
     */
    record UserRating(RatingSummary rating) {}
}
