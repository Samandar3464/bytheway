package uz.bytheway.feedback.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.feedback.application.ComplaintService;
import uz.bytheway.feedback.application.ComplaintService.ComplaintView;
import uz.bytheway.feedback.domain.Complaint;
import uz.bytheway.feedback.domain.ComplaintReason;
import uz.bytheway.feedback.domain.ComplaintStatus;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;

/** Administrator huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
class ComplaintController {

    private final ComplaintService service;

    ComplaintController(ComplaintService service) {
        this.service = service;
    }

    @PostMapping("/api/v1/bookings/{id}/complaint")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void file(
            @CurrentUserId UUID userId,
            @PathVariable UUID id,
            @Valid @RequestBody ComplaintRequest request) {
        service.file(userId, id, request.reason(), request.comment());
    }

    @GetMapping("/api/v1/admin/complaints")
    PageResponse<ComplaintView> list(
            @RequestParam(defaultValue = "OPEN") ComplaintStatus status,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(status, PageRequest.of(page, size)));
    }

    @GetMapping("/api/v1/admin/users/{userId}/complaints")
    PageResponse<ComplaintView> listAgainst(
            @PathVariable UUID userId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.listAgainst(userId, PageRequest.of(page, size)));
    }

    @PostMapping("/api/v1/admin/complaints/{id}/resolve")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void resolve(
            @CurrentUserId UUID adminId,
            @PathVariable UUID id,
            @Valid @RequestBody ResolveRequest request) {
        service.resolve(adminId, id, request.resolution());
    }

    record ComplaintRequest(
            @NotNull ComplaintReason reason,
            @Size(max = Complaint.MAX_COMMENT_LENGTH) String comment) {}

    record ResolveRequest(@NotBlank @Size(max = 500) String resolution) {}
}
