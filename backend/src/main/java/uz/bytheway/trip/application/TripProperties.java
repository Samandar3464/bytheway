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
import uz.bytheway.shared.BusinessException;

@Validated
@ConfigurationProperties("app.trip")
public record TripProperties(
        @Positive double defaultRadiusKm,
        @Positive double minRadiusKm,
        @Positive double maxRadiusKm,
        @NotNull @Valid Traffic traffic) {

    private static final int METERS_IN_KM = 1000;

    int radiusMeters(Double requestedKm) {
        double km = requestedKm == null ? defaultRadiusKm : requestedKm;
        if (km < minRadiusKm || km > maxRadiusKm) {
            throw new BusinessException(
                    BusinessException.Kind.INVALID,
                    "RADIUS_OUT_OF_RANGE",
                    "Radius %s km dan %s km gacha bo'lishi kerak"
                            .formatted(minRadiusKm, maxRadiusKm));
        }
        return toMeters(km);
    }

    public int maxRadiusMeters() {
        return toMeters(maxRadiusKm);
    }

    private static int toMeters(double km) {
        return Math.toIntExact(Math.round(km * METERS_IN_KM));
    }

    static double toKm(int meters) {
        return (double) meters / METERS_IN_KM;
    }

    /** OSRM jonli tirbandlikni bilmaydi, vaqt kun soatiga qarab tuzatiladi. */
    public record Traffic(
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

    public record Peak(@NotNull LocalTime from, @NotNull LocalTime to, @Positive double factor) {

        boolean covers(LocalTime time) {
            return !time.isBefore(from) && time.isBefore(to);
        }
    }
}
