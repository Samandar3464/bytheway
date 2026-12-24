package uz.bytheway.identity.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Size;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.identity.application.UserModerationService;
import uz.bytheway.identity.application.UserModerationService.ModeratedUser;
import uz.bytheway.identity.domain.UserStatus;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;
import uz.bytheway.shared.web.ReasonRequest;

/** Administrator huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/users")
class UserModerationController {

    private final UserModerationService service;

    UserModerationController(UserModerationService service) {
        this.service = service;
    }

    /** Ism yoki telefon bo'lagi bo'yicha qidiradi. */
    @GetMapping
    PageResponse<ModeratedUser> search(
            @RequestParam(defaultValue = "") @Size(max = 100) String query,
            @RequestParam(required = false) UserStatus status,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.search(query, status, PageRequest.of(page, size)));
    }

    @GetMapping("/{id}")
    ModeratedUser get(@PathVariable UUID id) {
        return service.get(id);
    }

    @PostMapping("/{id}/block")
    ModeratedUser block(
            @CurrentUserId UUID adminId,
            @PathVariable UUID id,
            @Valid @RequestBody ReasonRequest request) {
        return service.block(adminId, id, request.reason());
    }

    @PostMapping("/{id}/unblock")
    ModeratedUser unblock(@CurrentUserId UUID adminId, @PathVariable UUID id) {
        return service.unblock(adminId, id);
    }

    @PostMapping("/{id}/remove-photo")
    ModeratedUser removePhoto(
            @CurrentUserId UUID adminId,
            @PathVariable UUID id,
            @Valid @RequestBody ReasonRequest request) {
        return service.removePhoto(adminId, id, request.reason());
    }
}
