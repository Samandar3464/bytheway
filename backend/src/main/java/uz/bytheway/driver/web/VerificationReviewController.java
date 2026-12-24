package uz.bytheway.driver.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.UUID;
import org.springframework.data.domain.PageRequest;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.driver.application.VerificationReviewService;
import uz.bytheway.driver.application.VerificationReviewService.ReviewItem;
import uz.bytheway.driver.application.VerificationView;
import uz.bytheway.driver.domain.DocumentType;
import uz.bytheway.driver.domain.VerificationStatus;
import uz.bytheway.shared.ImageFormat;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.PageResponse;
import uz.bytheway.shared.web.ReasonRequest;

/** Administrator huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
class VerificationReviewController {

    private static final String PATH = "/api/v1/admin/driver-verifications";

    private final VerificationReviewService service;

    VerificationReviewController(VerificationReviewService service) {
        this.service = service;
    }

    @GetMapping(PATH)
    PageResponse<ReviewItem> list(
            @RequestParam(defaultValue = "PENDING") VerificationStatus status,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(service.list(status, PageRequest.of(page, size)));
    }

    @GetMapping("/api/v1/admin/users/{userId}/driver-verification")
    UserApplication ofUser(@PathVariable UUID userId) {
        return new UserApplication(service.findOfUser(userId).orElse(null));
    }

    @GetMapping(PATH + "/{id}/documents/{type}")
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

    @PostMapping(PATH + "/{id}/approve")
    VerificationView approve(@CurrentUserId UUID adminId, @PathVariable UUID id) {
        return service.approve(id, adminId);
    }

    @PostMapping(PATH + "/{id}/reject")
    VerificationView reject(
            @CurrentUserId UUID adminId,
            @PathVariable UUID id,
            @Valid @RequestBody ReasonRequest request) {
        return service.reject(id, adminId, request.reason());
    }

    @PostMapping(PATH + "/{id}/revoke")
    VerificationView revoke(
            @CurrentUserId UUID adminId,
            @PathVariable UUID id,
            @Valid @RequestBody ReasonRequest request) {
        return service.revoke(id, adminId, request.reason());
    }

    /**
     * @param application odam haydovchilikka ariza bermagan bo'lsa, {@code null}
     */
    record UserApplication(ReviewItem application) {}
}
