package uz.bytheway.shared;

import java.time.Duration;
import java.time.Instant;

/** Haydovchi va yo'lovchi e'loni uchun umumiy vaqt qoidasi. */
public final class DepartureTime {

    /** "Hozir" deb yuborilgan vaqt so'rov yetib kelguncha biroz o'tib ketadi. */
    private static final Duration TOLERANCE = Duration.ofMinutes(2);

    private DepartureTime() {}

    public static void requireNotPast(Instant departAt, Instant now) {
        if (departAt.isBefore(now.minus(TOLERANCE))) {
            throw new BusinessException(
                    BusinessException.Kind.INVALID,
                    "DEPARTURE_IN_PAST",
                    "Jo'nash vaqti o'tib ketgan");
        }
    }
}
