package uz.bytheway.matching.application;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param candidateLimit saralash uchun bazadan olinadigan eng yaqin safarlar soni
 * @param unratedScore hali baholanmagan haydovchi saralashda shu ball bilan qatnashadi
 */
@Validated
@ConfigurationProperties("app.matching")
record MatchingProperties(
        @Positive int candidateLimit,
        @PositiveOrZero double closenessWeight,
        @PositiveOrZero double timeWeight,
        @PositiveOrZero double priceWeight,
        @PositiveOrZero double ratingWeight,
        @Min(1) @Max(5) double unratedScore) {}
