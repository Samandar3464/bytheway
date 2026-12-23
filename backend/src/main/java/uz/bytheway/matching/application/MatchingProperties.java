package uz.bytheway.matching.application;

import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param candidateLimit saralash uchun bazadan olinadigan eng yaqin safarlar soni
 */
@Validated
@ConfigurationProperties("app.matching")
record MatchingProperties(
        @Positive int candidateLimit,
        @PositiveOrZero double closenessWeight,
        @PositiveOrZero double timeWeight,
        @PositiveOrZero double priceWeight) {}
