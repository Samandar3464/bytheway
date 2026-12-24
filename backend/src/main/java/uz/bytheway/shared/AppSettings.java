package uz.bytheway.shared;

import java.math.BigDecimal;
import java.time.Duration;
import java.util.EnumMap;
import java.util.Locale;
import java.util.Map;
import java.util.stream.Collectors;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

/**
 * Sinov natijasiga qarab o'zgartiriladigan qiymatlar. Har safar bazadan o'qiladi, shuning uchun
 * o'zgarish backend'ni qayta ishga tushirmasdan kuchga kiradi.
 */
@Component
public class AppSettings {

    private static final int SECONDS_IN_MINUTE = 60;

    private final JdbcClient jdbc;

    AppSettings(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    public double number(Setting setting) {
        return read(setting).doubleValue();
    }

    public Duration minutes(Setting setting) {
        BigDecimal seconds = read(setting).multiply(BigDecimal.valueOf(SECONDS_IN_MINUTE));
        return Duration.ofSeconds(seconds.longValue());
    }

    private BigDecimal read(Setting setting) {
        return jdbc.sql("select value from app_settings where name = ?")
                .param(setting.name().toLowerCase(Locale.ROOT))
                .query(BigDecimal.class)
                .single();
    }

    public Map<Setting, BigDecimal> all() {
        return jdbc
                .sql("select name, value from app_settings")
                .query((row, number) ->
                        Map.entry(
                                Setting.valueOf(row.getString("name").toUpperCase(Locale.ROOT)),
                                row.getBigDecimal("value").stripTrailingZeros()))
                .list()
                .stream()
                .collect(Collectors.toMap(Map.Entry::getKey, Map.Entry::getValue));
    }

    /**
     * Radius chegaralari bir-biriga bog'liq, shuning uchun hamma qator qulflanadi: ikki
     * administrator bir vaqtda o'zgartirsa ham kelishmagan qiymatlar qolmaydi.
     *
     * @return avvalgi qiymat
     */
    @Transactional(propagation = Propagation.MANDATORY)
    public BigDecimal change(Setting setting, BigDecimal value) {
        jdbc.sql("select name from app_settings order by name for update")
                .query(String.class)
                .list();
        setting.requireAllowed(value);
        Map<Setting, BigDecimal> values = new EnumMap<>(all());
        BigDecimal previous = values.put(setting, value);
        requireRadiusInOrder(values);
        jdbc.sql("update app_settings set value = ? where name = ?")
                .param(value)
                .param(setting.name().toLowerCase(Locale.ROOT))
                .update();
        return previous;
    }

    private static void requireRadiusInOrder(Map<Setting, BigDecimal> values) {
        BigDecimal usual = values.get(Setting.DRIVER_RADIUS_DEFAULT_KM);
        if (usual.compareTo(values.get(Setting.DRIVER_RADIUS_MIN_KM)) < 0
                || usual.compareTo(values.get(Setting.DRIVER_RADIUS_MAX_KM)) > 0) {
            throw new BusinessException(
                    BusinessException.Kind.INVALID,
                    "RADIUS_LIMITS_CONFLICT",
                    "Odatdagi radius eng kichigi va eng kattasi orasida bo'lishi kerak");
        }
    }

    /**
     * Bazadagi nomi shu nomning kichik harflisi, boshlang'ich qiymatlar migratsiyada. Chegaralar
     * adashib yozilgan qiymat qidiruvni yoki kelishuvni to'xtatib qo'yishidan saqlaydi.
     */
    public enum Setting {
        DRIVER_RADIUS_DEFAULT_KM("0.1", "50"),
        DRIVER_RADIUS_MIN_KM("0.1", "50"),
        DRIVER_RADIUS_MAX_KM("0.1", "50"),
        /** Yo'lovchi aytgan vaqtdan shuncha oldin yoki keyin kelgan mashina ham mos. */
        TIME_WINDOW_MINUTES("1", "120"),
        OFFER_PLANNED_TRIP_MINUTES("0.5", "60"),
        /** Haydovchi yo'lda bo'lsa, u tez o'tib ketadi va muddat qisqaroq. */
        OFFER_ACTIVE_TRIP_MINUTES("0.5", "60"),
        /** Haydovchi kelishilgan vaqtdan keyin yo'lovchini shuncha kutadi. */
        NO_SHOW_WAIT_MINUTES("1", "60"),
        /** Kuniga shuncha odam xarita ochsa, administrator ogohlantiriladi. */
        MAP_USERS_ALERT("1", "1000");

        private final BigDecimal min;
        private final BigDecimal max;

        Setting(String min, String max) {
            this.min = new BigDecimal(min);
            this.max = new BigDecimal(max);
        }

        public BigDecimal min() {
            return min;
        }

        public BigDecimal max() {
            return max;
        }

        private void requireAllowed(BigDecimal value) {
            if (value.compareTo(min) < 0 || value.compareTo(max) > 0) {
                throw new BusinessException(
                        BusinessException.Kind.INVALID,
                        "SETTING_OUT_OF_RANGE",
                        "Qiymat %s dan %s gacha bo'lishi kerak"
                                .formatted(min.toPlainString(), max.toPlainString()));
            }
        }
    }
}
