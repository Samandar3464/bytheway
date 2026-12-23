package uz.bytheway.offer.application;

import jakarta.validation.constraints.NotNull;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/** Javob kutish muddati. Haydovchi yo'lda bo'lsa, u tez o'tib ketadi va muddat qisqaroq. */
@Validated
@ConfigurationProperties("app.offer")
record OfferProperties(@NotNull Duration plannedTripTtl, @NotNull Duration activeTripTtl) {}
