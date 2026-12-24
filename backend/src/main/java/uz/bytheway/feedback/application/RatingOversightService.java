package uz.bytheway.feedback.application;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.feedback.RatingSummary;
import uz.bytheway.feedback.domain.Rating;
import uz.bytheway.feedback.domain.Ratings;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;

/** Administrator odamga kim qanday baho qo'yganini ko'radi (F25). */
@Service
public class RatingOversightService {

    private final Ratings ratings;
    private final IdentityApi identity;

    RatingOversightService(Ratings ratings, IdentityApi identity) {
        this.ratings = ratings;
        this.identity = identity;
    }

    /** Hali baholanmagan bo'lsa, bo'sh. */
    @Transactional(readOnly = true)
    public Optional<RatingSummary> summarize(UUID userId) {
        return Optional.ofNullable(ratings.summarize(List.of(userId)).get(userId));
    }

    @Transactional(readOnly = true)
    public Page<ReceivedRating> listReceived(UUID userId, Pageable pageable) {
        Page<Rating> page = ratings.findReceived(userId, pageable);
        Map<UUID, UserSummary> authors =
                identity.findUsers(page.stream().map(Rating::authorId).distinct().toList());
        return page.map(rating ->
                new ReceivedRating(
                        rating.bookingId(),
                        authors.get(rating.authorId()),
                        rating.score(),
                        rating.comment(),
                        rating.createdAt()));
    }

    public record ReceivedRating(
            UUID bookingId, UserSummary author, int score, String comment, Instant createdAt) {}
}
