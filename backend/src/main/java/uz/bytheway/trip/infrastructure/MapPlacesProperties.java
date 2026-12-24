package uz.bytheway.trip.infrastructure;

import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param file infra/map-places tayyorlagan fayl, bo'sh bo'lsa faqat ko'cha nomi ko'rsatiladi
 * @param maxDistanceMeters bundan uzoqdagi bino odam tanlagan bino emas
 */
@Validated
@ConfigurationProperties("app.map-places")
record MapPlacesProperties(@NotNull String file, @Positive int maxDistanceMeters) {}
