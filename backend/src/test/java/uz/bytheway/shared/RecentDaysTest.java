package uz.bytheway.shared;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneOffset;
import java.util.List;
import org.junit.jupiter.api.Test;
import uz.bytheway.shared.RecentDays.Day;

class RecentDaysTest {

    /** Toshkentda bu payt 24-dekabr, soat 00:30. */
    private static final Clock CLOCK =
            Clock.fixed(Instant.parse("2026-12-23T19:30:00Z"), ZoneOffset.UTC);

    @Test
    void startsDayAtTashkentMidnight() {
        assertThat(RecentDays.last(1, CLOCK).start()).isEqualTo("2026-12-23T19:00:00Z");
    }

    @Test
    void fillsDaysWithoutRecordsWithZero() {
        LocalDate today = LocalDate.of(2026, 12, 24);

        assertThat(RecentDays.last(3, CLOCK).fill(List.of(count(today.minusDays(1), 4))))
                .containsExactly(
                        new Day(today.minusDays(2), 0),
                        new Day(today.minusDays(1), 4),
                        new Day(today, 0));
    }

    private static DayCount count(LocalDate day, long total) {
        return new DayCount() {
            @Override
            public LocalDate getDay() {
                return day;
            }

            @Override
            public long getTotal() {
                return total;
            }
        };
    }
}
