package uz.bytheway.identity.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.util.UUID;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.identity.application.ProfileService;
import uz.bytheway.identity.domain.Language;
import uz.bytheway.identity.domain.Role;
import uz.bytheway.identity.domain.User;
import uz.bytheway.shared.web.CurrentUserId;

@RestController
@RequestMapping("/api/v1/me")
class ProfileController {

    private final ProfileService profileService;

    ProfileController(ProfileService profileService) {
        this.profileService = profileService;
    }

    @GetMapping
    ProfileResponse get(@CurrentUserId UUID userId) {
        return ProfileResponse.from(profileService.get(userId));
    }

    @PutMapping
    ProfileResponse update(
            @CurrentUserId UUID userId, @Valid @RequestBody UpdateProfileRequest request) {
        return ProfileResponse.from(
                profileService.update(userId, request.name(), request.language()));
    }

    record UpdateProfileRequest(
            @NotBlank @Size(max = 100) String name, @NotNull Language language) {}

    record ProfileResponse(
            UUID id, String name, String phone, String photoUrl, Language language, Role role) {

        static ProfileResponse from(User user) {
            return new ProfileResponse(
                    user.id(),
                    user.name(),
                    user.phone(),
                    user.photoUrl(),
                    user.language(),
                    user.role());
        }
    }
}
