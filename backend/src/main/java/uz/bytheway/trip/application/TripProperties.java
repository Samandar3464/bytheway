package uz.bytheway.trip.application;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import java.time.Duration;
import java.time.Instant;
import java.time.LocalTime;
import java.time.ZoneId;
import java.util.List;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties("app.trip")
record TripProperties(@NotNull @Valid Traffic traffic) {

    /** OSRM jonli tirbandlikni bilmaydi, vaqt kun soatiga qarab tuzatiladi. */
    record Traffic(
            @NotNull ZoneId zone,
            @Positive double defaultFactor,
            @NotNull List<@Valid Peak> peaks) {

        Duration adjust(Duration freeFlow, Instant departAt) {
            LocalTime time = departAt.atZone(zone).toLocalTime();
            double factor =
                    peaks.stream()
                            .filter(peak -> peak.covers(time))
                            .findFirst()
                            .map(Peak::factor)
                            .orElse(defaultFactor);
            return Duration.ofSeconds(Math.round(freeFlow.toSeconds() * factor));
        }
    }

    record Peak(@NotNull LocalTime from, @NotNull LocalTime to, @Positive double factor) {

        boolean covers(LocalTime time) {
            return !time.isBefore(from) && time.isBefore(to);
        }
    }
}
