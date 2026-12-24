package uz.bytheway.settings.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.util.List;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.settings.application.SettingsService;
import uz.bytheway.settings.application.SettingsService.SettingView;
import uz.bytheway.shared.AppSettings.Setting;
import uz.bytheway.shared.web.CurrentUserId;

/** Faqat bosh administrator uchun, SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/settings")
class SettingsController {

    private final SettingsService service;

    SettingsController(SettingsService service) {
        this.service = service;
    }

    @GetMapping
    Settings list() {
        return new Settings(service.list());
    }

    @PostMapping("/{name}/change")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void change(
            @CurrentUserId UUID adminId,
            @PathVariable Setting name,
            @Valid @RequestBody ChangeRequest request) {
        service.change(adminId, name, request.value(), request.reason());
    }

    record Settings(List<SettingView> items) {}

    record ChangeRequest(
            @NotNull @Digits(integer = 6, fraction = 2) BigDecimal value,
            @NotBlank @Size(max = 500) String reason) {}
}
