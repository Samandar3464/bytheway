package uz.bytheway.settings;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Duration;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;
import uz.bytheway.shared.AppSettings;
import uz.bytheway.shared.AppSettings.Setting;

@IntegrationTest
class SettingsApiTest {

    private static final String SETTINGS = "/api/v1/admin/settings";

    @Autowired ApiClient api;
    @Autowired AppSettings settings;
    @Autowired JdbcClient jdbc;

    private Session chief;

    @BeforeEach
    void prepare() throws Exception {
        chief = api.loginAdmin();
    }

    @AfterEach
    void restore() {
        jdbc.sql("update app_settings set value = 3 where name = 'no_show_wait_minutes'").update();
    }

    @Test
    void changesValueAtOnceAndRecordsIt() throws Exception {
        change("NO_SHOW_WAIT_MINUTES", "4.5").andExpect(status().isNoContent());

        assertThat(settings.minutes(Setting.NO_SHOW_WAIT_MINUTES))
                .isEqualTo(Duration.ofSeconds(270));
        api.get(chief, SETTINGS)
                .andExpect(jsonPath("$.items", hasSize(Setting.values().length)))
                .andExpect(
                        jsonPath(
                                "$.items[?(@.name == 'NO_SHOW_WAIT_MINUTES')].value",
                                contains(4.5)));
        api.get(chief, "/api/v1/admin/actions?action=SETTING_CHANGED")
                .andExpect(jsonPath("$.items[0].change").value("NO_SHOW_WAIT_MINUTES: 3 → 4.5"))
                .andExpect(jsonPath("$.items[0].reason").value("Sinov"))
                .andExpect(jsonPath("$.items[0].targetId", nullValue()));
    }

    @ParameterizedTest
    @CsvSource({
        "NO_SHOW_WAIT_MINUTES, 0, SETTING_OUT_OF_RANGE",
        "MAP_USERS_ALERT, 1001, SETTING_OUT_OF_RANGE",
        "NO_SHOW_WAIT_MINUTES, 3.123, VALIDATION_FAILED",
        "DRIVER_RADIUS_MAX_KM, 0.7, RADIUS_LIMITS_CONFLICT",
        "DRIVER_RADIUS_MIN_KM, 2, RADIUS_LIMITS_CONFLICT",
        "DRIVER_RADIUS_DEFAULT_KM, 11, RADIUS_LIMITS_CONFLICT"
    })
    void refusesValueThatWouldBreakTheService(String name, String value, String code)
            throws Exception {
        double before = settings.number(Setting.valueOf(name));

        change(name, value)
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value(code));

        assertThat(settings.number(Setting.valueOf(name))).isEqualTo(before);
    }

    @Test
    void refusesUnknownSetting() throws Exception {
        change("UNKNOWN", "1").andExpect(status().isBadRequest());
    }

    @Test
    void showsHowManyPeopleOpenedTheMapToday() throws Exception {
        jdbc.sql("delete from map_openings").update();
        api.post(api.loginNewUser(), "/api/v1/map-openings", "").andExpect(status().isNoContent());

        api.get(chief, "/api/v1/admin/map-usage").andExpect(jsonPath("$.usersToday").value(1));
    }

    private ResultActions change(String name, String value) throws Exception {
        return api.post(
                chief,
                SETTINGS + "/" + name + "/change",
                "{\"value\":%s,\"reason\":\"Sinov\"}".formatted(value));
    }
}
