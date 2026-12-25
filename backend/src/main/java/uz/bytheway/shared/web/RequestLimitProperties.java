package uz.bytheway.shared.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Positive;
import java.time.Duration;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.validation.annotation.Validated;

@Validated
@ConfigurationProperties("app.request-limits")
record RequestLimitProperties(
        @NotNull @Valid Limit login,
        @NotNull @Valid Limit listing,
        @NotNull @Valid Limit offer,
        @NotNull @Valid Limit photo,
        @NotNull @Valid Limit search,
        @NotNull @Valid Limit placeName,
        @NotNull @Valid Limit document) {

    Limit of(RequestLimit.Action action) {
        return switch (action) {
            case LOGIN -> login;
            case LISTING -> listing;
            case OFFER -> offer;
            case PHOTO -> photo;
            case SEARCH -> search;
            case PLACE_NAME -> placeName;
            case DOCUMENT -> document;
        };
    }

    record Limit(@Positive int count, @NotNull Duration per) {}
}
