package uz.bytheway.riderequest.domain;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.assertj.core.api.ThrowableAssert.ThrowingCallable;
import org.junit.jupiter.api.Test;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.GeoPoint;

class RideRequestTest {

    private static final Instant DEPARTURE = Instant.parse("2027-01-10T08:00:00Z");
    private static final Duration WINDOW = Duration.ofMinutes(10);
    private static final Duration HIDDEN_FOR = Duration.ofMinutes(30);

    private final RideRequest request =
            RideRequest.open(
                    UUID.randomUUID(),
                    new GeoPoint(41.30, 69.20),
                    new GeoPoint(41.30, 69.25),
                    DEPARTURE,
                    WINDOW,
                    1,
                    10_000,
                    DEPARTURE.minus(Duration.ofHours(1)));

    @Test
    void staysOpenUntilTheWindowEnds() {
        assertThat(request.statusAt(DEPARTURE.plus(WINDOW).minusSeconds(1)))
                .isEqualTo(RideRequestStatus.OPEN);
        assertThat(request.statusAt(DEPARTURE.plus(WINDOW))).isEqualTo(RideRequestStatus.EXPIRED);
    }

    @Test
    void hiddenRequestCanStillBeCancelled() {
        request.cancel(DEPARTURE.plus(WINDOW));

        assertThat(request.statusAt(DEPARTURE)).isEqualTo(RideRequestStatus.CANCELLED);
    }

    @Test
    void extensionAddsToRemainingTime() {
        request.extend(Duration.ofMinutes(15), HIDDEN_FOR, DEPARTURE);

        assertThat(request.windowEnd()).isEqualTo(DEPARTURE.plus(WINDOW).plusSeconds(15 * 60));
        assertThat(request.departAt()).isEqualTo(DEPARTURE);
    }

    @Test
    void extensionShowsHiddenRequestAgain() {
        Instant later = DEPARTURE.plus(WINDOW).plus(HIDDEN_FOR).minusSeconds(1);

        request.extend(Duration.ofMinutes(15), HIDDEN_FOR, later);

        assertThat(request.statusAt(later)).isEqualTo(RideRequestStatus.OPEN);
        assertThat(request.windowEnd()).isEqualTo(later.plusSeconds(15 * 60));
    }

    @Test
    void abandonedOrMatchedRequestCannotBeExtended() {
        assertClosed(
                () -> request.extend(WINDOW, HIDDEN_FOR, DEPARTURE.plus(WINDOW).plus(HIDDEN_FOR)));
        request.match(DEPARTURE);
        assertClosed(() -> request.extend(WINDOW, HIDDEN_FOR, DEPARTURE));
    }

    private static void assertClosed(ThrowingCallable action) {
        assertThatThrownBy(action)
                .isInstanceOfSatisfying(
                        BusinessException.class,
                        error -> assertThat(error.code()).isEqualTo("RIDE_REQUEST_CLOSED"));
    }

    @Test
    void movesWhileOpen() {
        GeoPoint home = new GeoPoint(41.31, 69.21);
        GeoPoint work = new GeoPoint(41.31, 69.26);

        assertThat(request.move(home, work, DEPARTURE)).isTrue();
        assertThat(request.move(home, work, DEPARTURE)).isFalse();

        assertThat(request.pickup()).isEqualTo(home);
        assertThat(request.dropoff()).isEqualTo(work);
    }

    @Test
    void matchedRequestCannotBeMoved() {
        request.match(DEPARTURE);

        assertThatThrownBy(() -> request.move(request.dropoff(), request.pickup(), DEPARTURE))
                .isInstanceOfSatisfying(
                        BusinessException.class,
                        error -> assertThat(error.code()).isEqualTo("RIDE_REQUEST_CLOSED"));
    }

    @Test
    void reopensMatchedRequestOnlyWhileItsTimeHasNotPassed() {
        assertThat(request.reopen(DEPARTURE)).isFalse();
        request.match(DEPARTURE);

        assertThat(request.reopen(DEPARTURE.plus(WINDOW))).isFalse();
        assertThat(request.statusAt(DEPARTURE)).isEqualTo(RideRequestStatus.MATCHED);
        assertThat(request.reopen(DEPARTURE)).isTrue();
        assertThat(request.statusAt(DEPARTURE)).isEqualTo(RideRequestStatus.OPEN);
    }

    @Test
    void cancelledRequestDoesNotBecomeExpired() {
        request.cancel(DEPARTURE);

        assertThat(request.statusAt(DEPARTURE.plus(Duration.ofDays(1))))
                .isEqualTo(RideRequestStatus.CANCELLED);
    }
}
