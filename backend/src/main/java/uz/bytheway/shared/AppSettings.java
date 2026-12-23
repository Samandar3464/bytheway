package uz.bytheway.shared;

import java.math.BigDecimal;
import java.time.Duration;
import java.util.Locale;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;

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

    /** Bazadagi nomi shu nomning kichik harflisi, boshlang'ich qiymatlar migratsiyada. */
    public enum Setting {
        DRIVER_RADIUS_DEFAULT_KM,
        DRIVER_RADIUS_MIN_KM,
        DRIVER_RADIUS_MAX_KM,
        /** Yo'lovchi aytgan vaqtdan shuncha oldin yoki keyin kelgan mashina ham mos. */
        TIME_WINDOW_MINUTES,
        OFFER_PLANNED_TRIP_MINUTES,
        /** Haydovchi yo'lda bo'lsa, u tez o'tib ketadi va muddat qisqaroq. */
        OFFER_ACTIVE_TRIP_MINUTES,
        /** Haydovchi kelishilgan vaqtdan keyin yo'lovchini shuncha kutadi. */
        NO_SHOW_WAIT_MINUTES,
        /** Kuniga shuncha odam xarita ochsa, administrator ogohlantiriladi. */
        MAP_USERS_ALERT
    }
}
