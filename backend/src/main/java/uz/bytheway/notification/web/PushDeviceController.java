package uz.bytheway.notification.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.notification.application.PushService;
import uz.bytheway.shared.web.CurrentUserId;

@RestController
@RequestMapping("/api/v1/push-devices")
class PushDeviceController {

    private final PushService pushes;

    PushDeviceController(PushService pushes) {
        this.pushes = pushes;
    }

    @PostMapping
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void register(@CurrentUserId UUID userId, @Valid @RequestBody RegisterDeviceRequest request) {
        pushes.register(userId, request.installationId());
    }

    /**
     * @param installationId ilovaning Firebase'dagi manzili (FID)
     */
    record RegisterDeviceRequest(@NotBlank @Size(max = 255) String installationId) {}
}
