package uz.bytheway.trip.application;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import java.time.Instant;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.List;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import uz.bytheway.trip.application.TripProperties.Peak;
import uz.bytheway.trip.application.TripProperties.Traffic;

class TrafficTest {

    private final Traffic traffic =
            new Traffic(
                    ZoneId.of("Asia/Tashkent"),
                    1.2,
                    List.of(new Peak(LocalTime.of(17, 0), LocalTime.of(20, 0), 2)));

    @ParameterizedTest
    @CsvSource({"2027-01-10T11:59:59Z, 12", "2027-01-10T12:00:00Z, 20", "2027-01-10T15:00:00Z, 12"})
    void slowsDownDuringLocalPeakHours(Instant departAt, long minutes) {
        assertThat(traffic.adjust(Duration.ofMinutes(10), departAt))
                .isEqualTo(Duration.ofMinutes(minutes));
    }
}
