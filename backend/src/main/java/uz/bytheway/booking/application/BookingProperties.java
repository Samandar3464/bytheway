package uz.bytheway.booking.application;

import jakarta.validation.constraints.NotNull;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param noShowWait haydovchi kelishilgan vaqtdan keyin yo'lovchini shuncha kutadi
 */
@Validated
@ConfigurationProperties("app.booking")
record BookingProperties(@NotNull Duration noShowWait) {}
