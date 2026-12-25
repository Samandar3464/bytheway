package uz.bytheway.riderequest.application;

import jakarta.validation.constraints.NotNull;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param remindBefore muddat tugashidan qancha oldin yo'lovchidan so'raladi
 * @param cancelAfter muddati tugagan e'lon shuncha vaqt uzaytirishni kutadi, keyin bekor bo'ladi
 */
@Validated
@ConfigurationProperties("app.ride-request")
record RideRequestProperties(@NotNull Duration remindBefore, @NotNull Duration cancelAfter) {}
