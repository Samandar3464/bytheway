package uz.bytheway.trip.infrastructure;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import java.net.URI;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param maxRoadDistanceMeters nuqta yo'ldan bundan uzoq bo'lsa, marshrut hisoblanmaydi
 */
@Validated
@ConfigurationProperties("app.osrm")
record OsrmProperties(
        @NotNull URI url,
        @NotNull Duration connectTimeout,
        @NotNull Duration readTimeout,
        @Positive int maxRoadDistanceMeters,
        @NotNull @Valid PlaceName placeName) {

    /**
     * @param roadsToCheck nomli ko'cha shuncha eng yaqin yo'l bo'lagi orasidan izlanadi
     * @param maxDistanceMeters bundan uzoqdagi ko'cha nuqtaning nomi bo'la olmaydi
     */
    record PlaceName(@Positive int roadsToCheck, @Positive int maxDistanceMeters) {}
}
