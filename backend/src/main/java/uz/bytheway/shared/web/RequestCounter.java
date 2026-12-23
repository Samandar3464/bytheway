package uz.bytheway.shared.web;

import java.sql.Timestamp;
import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** Hisob bazada: server qayta ishga tushsa ham, ikkinchi server qo'shilsa ham chegara bitta. */
@Component
class RequestCounter {

    private static final Duration RETENTION = Duration.ofDays(1);

    private final JdbcClient jdbc;
    private final Clock clock;

    RequestCounter(JdbcClient jdbc, Clock clock) {
        this.jdbc = jdbc;
        this.clock = clock;
    }

    /** So'rovni sanaydi. Bitta SQL buyrug'i, shuning uchun parallel so'rovlar ham yo'qolmaydi. */
    boolean allows(RequestLimit.Action action, String caller, RequestLimitProperties.Limit limit) {
        Instant now = clock.instant();
        int used =
                jdbc.sql(
                                """
                                insert into request_counts as current (action, caller, window_started_at, used)
                                values (:action, :caller, :now, 1)
                                on conflict (action, caller) do update set
                                    used = case when current.window_started_at <= :expired
                                        then 1 else current.used + 1 end,
                                    window_started_at = case when current.window_started_at <= :expired
                                        then excluded.window_started_at else current.window_started_at end
                                returning used
                                """)
                        .param("action", action.name())
                        .param("caller", caller)
                        .param("now", Timestamp.from(now))
                        .param("expired", Timestamp.from(now.minus(limit.per())))
                        .query(Integer.class)
                        .single();
        return used <= limit.count();
    }

    @Scheduled(cron = "0 30 22 * * *", zone = "UTC")
    void deleteOld() {
        jdbc.sql("delete from request_counts where window_started_at < ?")
                .param(Timestamp.from(clock.instant().minus(RETENTION)))
                .update();
    }
}
