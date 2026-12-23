package uz.bytheway.feedback.domain;

import java.time.Instant;
import java.util.UUID;

/** Safar tugagach bir tomonning ikkinchisiga qo'ygan bahosi. Keyin o'zgartirilmaydi. */
public record Rating(
        UUID bookingId, UUID authorId, UUID ratedId, int score, String comment, Instant createdAt) {

    public static final int MIN_SCORE = 1;
    public static final int MAX_SCORE = 5;
    public static final int MAX_COMMENT_LENGTH = 500;

    public Rating {
        if (score < MIN_SCORE || score > MAX_SCORE) {
            throw new IllegalArgumentException("Score is out of range: " + score);
        }
        comment = comment == null || comment.isBlank() ? null : comment.strip();
    }
}
