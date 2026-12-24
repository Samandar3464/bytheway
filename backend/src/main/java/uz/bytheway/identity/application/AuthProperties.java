package uz.bytheway.identity.application;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.PositiveOrZero;
import java.time.Duration;
import java.util.Set;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param directCodesPerDay botni ochmasdan bitta raqamga bir kunda yuboriladigan kodlar soni
 * @param adminPhones shu telefon bilan kirgan foydalanuvchi bosh administrator bo'ladi
 */
@Validated
@ConfigurationProperties("app.auth")
public record AuthProperties(
        @NotBlank String jwtSecret,
        @NotNull Duration accessTokenTtl,
        @NotNull Duration refreshTokenTtl,
        @NotNull Duration loginRequestTtl,
        @Positive int maxCodeAttempts,
        @PositiveOrZero int directCodesPerDay,
        @NotNull Set<String> adminPhones) {}
