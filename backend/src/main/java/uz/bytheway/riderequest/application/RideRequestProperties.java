package uz.bytheway.riderequest.application;

import jakarta.validation.constraints.NotNull;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

/**
 * @param timeWindow yo'lovchi aytgan vaqtdan shuncha oldin yoki keyin kelgan mashina ham mos
 */
@Validated
@ConfigurationProperties("app.ride-request")
record RideRequestProperties(@NotNull Duration timeWindow) {}
