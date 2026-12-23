package uz.bytheway.notification.infrastructure;

import jakarta.validation.constraints.NotNull;
import java.net.URI;
import java.nio.file.Path;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param credentialsFile Firebase service account kaliti. Fayl bo'lmasa, push o'chiq
 * @param timeToLive telefon internetsiz bo'lsa, xabar shu muddat kutadi
 */
@Validated
@ConfigurationProperties("app.push")
record PushProperties(
        Path credentialsFile,
        @NotNull URI fcmUrl,
        @NotNull Duration connectTimeout,
        @NotNull Duration readTimeout,
        @NotNull Duration timeToLive) {}
