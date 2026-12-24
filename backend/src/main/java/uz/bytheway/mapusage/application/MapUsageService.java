package uz.bytheway.mapusage.application;

import java.time.Clock;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.UUID;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import uz.bytheway.identity.AdminMessenger;
import uz.bytheway.shared.AppSettings;
import uz.bytheway.shared.AppSettings.Setting;

/** Bepul Yandex xaritasining kunlik foydalanuvchi chegarasini kuzatadi. */
@Service
public class MapUsageService {

    private static final ZoneId ZONE = ZoneId.of("Asia/Tashkent");
    private static final int RETENTION_DAYS = 30;

    private final MapOpenings openings;
    private final AdminMessenger admins;
    private final AppSettings settings;
    private final Clock clock;

    MapUsageService(
            MapOpenings openings, AdminMessenger admins, AppSettings settings, Clock clock) {
        this.openings = openings;
        this.admins = admins;
        this.settings = settings;
        this.clock = clock;
    }

    /**
     * Tranzaksiya ataylab ochilmagan: har yozuv darrov ko'rinadi, shuning uchun bir vaqtda ochgan
     * odamlarning oxirgisi hammasini sanaydi va chegara sezilmay o'tib ketmaydi.
     */
    public void recordOpening(UUID userId) {
        LocalDate today = today();
        if (!openings.add(today, userId)) {
            return;
        }
        int users = openings.countUsers(today);
        if (users >= settings.number(Setting.MAP_USERS_ALERT) && openings.markAlerted(today)) {
            admins.send("admin.mapUsage", users);
        }
    }

    public int countUsersToday() {
        return openings.countUsers(today());
    }

    @Scheduled(cron = "0 45 22 * * *", zone = "UTC")
    void deleteOld() {
        openings.deleteBefore(today().minusDays(RETENTION_DAYS));
    }

    private LocalDate today() {
        return LocalDate.ofInstant(clock.instant(), ZONE);
    }
}
