package uz.bytheway.identity.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.identity.application.AdministratorService;
import uz.bytheway.identity.application.UserModerationService.ModeratedUser;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;
import uz.bytheway.shared.web.ReasonRequest;

/** Faqat bosh administrator uchun, SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/administrators")
class AdministratorController {

    private final AdministratorService service;

    AdministratorController(AdministratorService service) {
        this.service = service;
    }

    @GetMapping
    PageResponse<ModeratedUser> list(
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(PageRequest.of(page, size)));
    }

    @PostMapping("/{userId}/appoint")
    ModeratedUser appoint(
            @CurrentUserId UUID adminId,
            @PathVariable UUID userId,
            @Valid @RequestBody ReasonRequest request) {
        return service.appoint(adminId, userId, request.reason());
    }

    @PostMapping("/{userId}/dismiss")
    ModeratedUser dismiss(
            @CurrentUserId UUID adminId,
            @PathVariable UUID userId,
            @Valid @RequestBody ReasonRequest request) {
        return service.dismiss(adminId, userId, request.reason());
    }
}
