package uz.bytheway.identity.application;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.time.Duration;
import java.util.Set;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param adminPhones shu telefon bilan kirgan foydalanuvchi administrator bo'ladi
 */
@Validated
@ConfigurationProperties("app.auth")
public record AuthProperties(
        @NotBlank String telegramClientId,
        @NotBlank String jwtSecret,
        @NotNull Duration accessTokenTtl,
        @NotNull Duration refreshTokenTtl,
        @NotNull Duration telegramTokenMaxAge,
        @NotNull Set<String> adminPhones) {}
