package uz.bytheway.settings.application;

import java.math.BigDecimal;
import java.util.Arrays;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.shared.AdminActed;
import uz.bytheway.shared.AdminAction;
import uz.bytheway.shared.AppSettings;
import uz.bytheway.shared.AppSettings.Setting;

/** Bosh administrator sozlamalarni paneldan o'zgartiradi (F27). */
@Service
public class SettingsService {

    private final AppSettings settings;
    private final ApplicationEventPublisher events;

    SettingsService(AppSettings settings, ApplicationEventPublisher events) {
        this.settings = settings;
        this.events = events;
    }

    @Transactional(readOnly = true)
    public List<SettingView> list() {
        Map<Setting, BigDecimal> values = settings.all();
        return Arrays.stream(Setting.values())
                .map(setting ->
                        new SettingView(setting, values.get(setting), setting.min(), setting.max()))
                .toList();
    }

    @Transactional
    public void change(UUID adminId, Setting setting, BigDecimal value, String reason) {
        BigDecimal previous = settings.change(setting, value);
        if (previous.compareTo(value) == 0) {
            return;
        }
        String change =
                "%s: %s → %s".formatted(setting, previous.toPlainString(), value.toPlainString());
        events.publishEvent(
                new AdminActed(adminId, AdminAction.SETTING_CHANGED, null, null, reason, change));
    }

    public record SettingView(Setting name, BigDecimal value, BigDecimal min, BigDecimal max) {}
}
