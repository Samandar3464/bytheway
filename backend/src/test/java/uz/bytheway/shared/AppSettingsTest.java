package uz.bytheway.shared;

import static org.assertj.core.api.Assertions.assertThat;

import java.time.Duration;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.EnumSource;
import org.springframework.beans.factory.annotation.Autowired;
import uz.bytheway.IntegrationTest;
import uz.bytheway.shared.AppSettings.Setting;

@IntegrationTest
class AppSettingsTest {

    @Autowired AppSettings settings;

    @ParameterizedTest
    @EnumSource
    void everySettingHasInitialValue(Setting setting) {
        assertThat(settings.number(setting)).isPositive();
    }

    @Test
    void readsMinutesAsDuration() {
        assertThat(settings.minutes(Setting.OFFER_PLANNED_TRIP_MINUTES))
                .isEqualTo(Duration.ofMinutes(5));
    }
}
