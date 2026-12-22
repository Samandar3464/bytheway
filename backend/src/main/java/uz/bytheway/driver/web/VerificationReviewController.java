package uz.bytheway.driver.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.driver.application.ImageFormat;
import uz.bytheway.driver.application.VerificationReviewService;
import uz.bytheway.driver.application.VerificationReviewService.ReviewItem;
import uz.bytheway.driver.application.VerificationView;
import uz.bytheway.driver.domain.DocumentType;
import uz.bytheway.driver.domain.VerificationStatus;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;

/** ADMIN huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/driver-verifications")
class VerificationReviewController {

    private final VerificationReviewService service;

    VerificationReviewController(VerificationReviewService service) {
        this.service = service;
    }

    @GetMapping
    PageResponse<ReviewItem> list(
            @RequestParam(defaultValue = "PENDING") VerificationStatus status,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(status, PageRequest.of(page, size)));
    }

    @GetMapping("/{id}/documents/{type}")
    ResponseEntity<byte[]> document(@PathVariable UUID id, @PathVariable DocumentType type) {
        byte[] content = service.document(id, type);
        String mediaType =
                ImageFormat.detect(content)
                        .map(ImageFormat::mediaType)
                        .orElse(MediaType.APPLICATION_OCTET_STREAM_VALUE);
        return ResponseEntity.ok()
                .cacheControl(CacheControl.noStore())
                .contentType(MediaType.parseMediaType(mediaType))
                .body(content);
    }

    @PostMapping("/{id}/approve")
    VerificationView approve(@CurrentUserId UUID adminId, @PathVariable UUID id) {
        return service.approve(id, adminId);
    }

    @PostMapping("/{id}/reject")
    VerificationView reject(
            @CurrentUserId UUID adminId,
            @PathVariable UUID id,
            @Valid @RequestBody RejectRequest request) {
        return service.reject(id, adminId, request.reason());
    }

    record RejectRequest(@NotBlank @Size(max = 500) String reason) {}
}
