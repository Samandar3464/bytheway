package uz.bytheway.feedback.application;

import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Optional;
import java.util.UUID;
import java.util.stream.Stream;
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
    public Page<OverseenRating> listReceived(UUID userId, Pageable pageable) {
        return viewsOf(ratings.findReceived(userId, pageable));
    }

    /** Hamma foydalanuvchining past baholari. */
    @Transactional(readOnly = true)
    public Page<OverseenRating> listUpTo(int maxScore, Pageable pageable) {
        return viewsOf(ratings.findUpTo(maxScore, pageable));
    }

    private Page<OverseenRating> viewsOf(Page<Rating> page) {
        Map<UUID, UserSummary> users =
                identity.findUsers(
                        page.stream()
                                .flatMap(rating -> Stream.of(rating.authorId(), rating.ratedId()))
                                .distinct()
                                .toList());
        return page.map(rating ->
                new OverseenRating(
                        rating.bookingId(),
                        users.get(rating.authorId()),
                        users.get(rating.ratedId()),
                        rating.score(),
                        rating.comment(),
                        rating.createdAt()));
    }

    public record OverseenRating(
            UUID bookingId,
            UserSummary author,
            UserSummary rated,
            int score,
            String comment,
            Instant createdAt) {}
}
