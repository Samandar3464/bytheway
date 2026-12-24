package uz.bytheway.audit.web;

import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import java.util.UUID;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.audit.application.AuditService;
import uz.bytheway.audit.application.AuditService.AuditView;
import uz.bytheway.audit.application.AuditService.Filter;
import uz.bytheway.shared.AdminAction;
import uz.bytheway.shared.web.NewestFirst;
import uz.bytheway.shared.web.PageResponse;

/** Administrator huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/actions")
class AuditController {

    private final AuditService service;

    AuditController(AuditService service) {
        this.service = service;
    }

    @GetMapping
    PageResponse<AuditView> list(
            @RequestParam(required = false) AdminAction action,
            @RequestParam(required = false) UUID personId,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return PageResponse.from(
                service.list(new Filter(action, personId), NewestFirst.page(page, size)));
    }
}
