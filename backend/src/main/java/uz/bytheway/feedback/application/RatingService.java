package uz.bytheway.feedback.application;

import java.time.Clock;
import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.booking.BookingApi;
import uz.bytheway.feedback.FeedbackApi;
import uz.bytheway.feedback.RatingSummary;
import uz.bytheway.feedback.domain.Rating;
import uz.bytheway.feedback.domain.Ratings;
import uz.bytheway.shared.BusinessException;

/** Tugagan safardan keyin ikki tomon bir-birini baholaydi (F13). */
@Service
public class RatingService implements FeedbackApi {

    private final Ratings ratings;
    private final BookingApi bookings;
    private final Clock clock;

    RatingService(Ratings ratings, BookingApi bookings, Clock clock) {
        this.ratings = ratings;
        this.bookings = bookings;
        this.clock = clock;
    }

    @Transactional
    public void rate(UUID authorId, UUID bookingId, int score, String comment) {
        UUID ratedId = bookings.requireCompanion(bookingId, authorId);
        Rating rating = new Rating(bookingId, authorId, ratedId, score, comment, clock.instant());
        if (!ratings.add(rating)) {
            throw new BusinessException(
                    BusinessException.Kind.CONFLICT,
                    "ALREADY_RATED",
                    "Bu safarni allaqachon baholagansiz");
        }
    }

    @Transactional(readOnly = true)
    public List<GivenRating> findGiven(UUID authorId, Collection<UUID> bookingIds) {
        return ratings.findScores(authorId, bookingIds).entrySet().stream()
                .map(entry -> new GivenRating(entry.getKey(), entry.getValue()))
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public Map<UUID, RatingSummary> findRatings(Collection<UUID> userIds) {
        return ratings.summarize(userIds);
    }

    public record GivenRating(UUID bookingId, int score) {}
}
