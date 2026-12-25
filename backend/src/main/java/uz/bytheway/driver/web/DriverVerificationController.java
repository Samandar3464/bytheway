package uz.bytheway.driver.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.io.IOException;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ModelAttribute;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import uz.bytheway.driver.application.DriverVerificationService;
import uz.bytheway.driver.application.VerificationView;
import uz.bytheway.driver.domain.VehicleDetails;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.RequestLimit;

@RestController
@RequestMapping("/api/v1/driver/verification")
class DriverVerificationController {

    private final DriverVerificationService service;

    DriverVerificationController(DriverVerificationService service) {
        this.service = service;
    }

    @RequestLimit(RequestLimit.Action.DOCUMENT)
    @PostMapping(consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    @ResponseStatus(HttpStatus.CREATED)
    VerificationView submit(
            @CurrentUserId UUID userId, @Valid @ModelAttribute SubmitRequest request)
            throws IOException {
        return service.submit(
                userId,
                new VehicleDetails(
                        request.model(), request.plate(), request.color(), request.seats()),
                request.driverLicense().getBytes(),
                request.vehicleRegistration().getBytes());
    }

    @GetMapping
    VerificationView get(@CurrentUserId UUID userId) {
        return service.get(userId);
    }

    record SubmitRequest(
            @NotBlank @Size(max = 60) String model,
            @NotNull @Pattern(regexp = "[0-9A-Za-z][0-9A-Za-z -]{3,14}") String plate,
            @NotBlank @Size(max = 30) String color,
            @NotNull @Min(1) @Max(8) Integer seats,
            @NotNull MultipartFile driverLicense,
            @NotNull MultipartFile vehicleRegistration) {}
}
