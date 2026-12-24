package uz.bytheway.shared;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/** Bugun bilan tugaydigan kunlar. Kun chegarasi Toshkent vaqtida, vaqt esa bazada UTC'da turadi. */
public record RecentDays(LocalDate first, LocalDate today) {

    public static final String ZONE = "Asia/Tashkent";

    public static RecentDays last(int days, Clock clock) {
        LocalDate today = LocalDate.ofInstant(clock.instant(), ZoneId.of(ZONE));
        return new RecentDays(today.minusDays(days - 1L), today);
    }

    public Instant start() {
        return first.atStartOfDay(ZoneId.of(ZONE)).toInstant();
    }

    /** Yozuvsiz kun nol bilan to'ldiriladi, aks holda grafikda kun tushib qoladi. */
    public List<Day> fill(List<DayCount> counts) {
        Map<LocalDate, Long> totals =
                counts.stream().collect(Collectors.toMap(DayCount::getDay, DayCount::getTotal));
        return first.datesUntil(today.plusDays(1))
                .map(date -> new Day(date, totals.getOrDefault(date, 0L)))
                .toList();
    }

    public record Day(LocalDate date, long count) {}
}
