package uz.bytheway.identity.infrastructure;

import jakarta.validation.constraints.NotNull;
import java.net.URI;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param token @BotFather bergan kalit. Bo'sh bo'lsa, server ishlaydi, lekin kirib bo'lmaydi
 * @param pollTimeout yangi xabar bo'lmasa, Telegram javobni shuncha ushlab turadi
 */
@Validated
@ConfigurationProperties("app.telegram-bot")
record TelegramBotProperties(
        @NotNull String token,
        @NotNull URI apiUrl,
        @NotNull Duration connectTimeout,
        @NotNull Duration readTimeout,
        @NotNull Duration pollTimeout,
        @NotNull Duration retryDelay) {

    boolean enabled() {
        return !token.isBlank();
    }

    /** Kalit manzil ichida turadi, record esa odatda hamma maydonini matnga chiqaradi. */
    @Override
    public String toString() {
        return "TelegramBotProperties[enabled=" + enabled() + "]";
    }
}
