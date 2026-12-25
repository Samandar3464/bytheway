package uz.bytheway;

import java.sql.Timestamp;
import java.time.Clock;
import java.time.Duration;
import java.util.concurrent.TimeUnit;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.modulith.events.FailedEventPublications;
import org.springframework.modulith.events.ResubmissionOptions;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/** Server yuborib ulgurmay o'chgan yoki xato bergan xabarlarni qayta yuboradi. */
@Component
class UnfinishedEvents {

    /** Push ham shuncha saqlanadi: eski "taklif keldi" xabari odamni faqat chalg'itadi. */
    private static final Duration STILL_USEFUL = Duration.ofHours(1);

    private final FailedEventPublications failed;
    private final JdbcClient jdbc;
    private final Clock clock;

    UnfinishedEvents(FailedEventPublications failed, JdbcClient jdbc, Clock clock) {
        this.failed = failed;
        this.jdbc = jdbc;
        this.clock = clock;
    }

    @Scheduled(fixedDelay = 1, timeUnit = TimeUnit.MINUTES)
    void resend() {
        jdbc.sql("delete from event_publication where publication_date < ?")
                .param(Timestamp.from(clock.instant().minus(STILL_USEFUL)))
                .update();
        failed.resubmit(ResubmissionOptions.defaults());
    }
}
