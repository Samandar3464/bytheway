package uz.bytheway.identity.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Past;
import jakarta.validation.constraints.Size;
import java.io.IOException;
import java.time.LocalDate;
import java.util.UUID;
import org.springframework.http.MediaType;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;
import uz.bytheway.identity.application.ProfilePhotoService;
import uz.bytheway.identity.application.ProfileService;
import uz.bytheway.identity.domain.Language;
import uz.bytheway.identity.domain.PersonalDetails;
import uz.bytheway.identity.domain.Role;
import uz.bytheway.identity.domain.User;
import uz.bytheway.shared.web.CurrentUserId;
import uz.bytheway.shared.web.RequestLimit;

@RestController
@RequestMapping("/api/v1/me")
class ProfileController {

    private final ProfileService profileService;
    private final ProfilePhotoService photos;

    ProfileController(ProfileService profileService, ProfilePhotoService photos) {
        this.profileService = profileService;
        this.photos = photos;
    }

    @GetMapping
    ProfileResponse get(@CurrentUserId UUID userId) {
        return ProfileResponse.from(profileService.get(userId));
    }

    @PutMapping
    ProfileResponse update(
            @CurrentUserId UUID userId, @Valid @RequestBody UpdateProfileRequest request) {
        return ProfileResponse.from(profileService.update(userId, request.toDetails()));
    }

    @RequestLimit(RequestLimit.Action.PHOTO)
    @PutMapping(value = "/photo", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    ProfileResponse changePhoto(@CurrentUserId UUID userId, @RequestParam MultipartFile photo)
            throws IOException {
        return ProfileResponse.from(photos.change(userId, photo.getBytes()));
    }

    @DeleteMapping("/photo")
    ProfileResponse removePhoto(@CurrentUserId UUID userId) {
        return ProfileResponse.from(photos.remove(userId));
    }

    record UpdateProfileRequest(
            @NotBlank @Size(max = 100) String firstName,
            @NotBlank @Size(max = 100) String lastName,
            @NotNull @Past LocalDate birthDate,
            @NotNull Language language) {

        PersonalDetails toDetails() {
            return new PersonalDetails(firstName, lastName, birthDate, language);
        }
    }

    /** Familiya va tug'ilgan sana bo'sh bo'lsa, ilova avval ro'yxatdan o'tkazadi. */
    record ProfileResponse(
            UUID id,
            String firstName,
            String lastName,
            LocalDate birthDate,
            String phone,
            UUID photoId,
            Language language,
            Role role) {

        static ProfileResponse from(User user) {
            return new ProfileResponse(
                    user.id(),
                    user.firstName(),
                    user.lastName(),
                    user.birthDate(),
                    user.phone(),
                    user.photoId(),
                    user.language(),
                    user.role());
        }
    }
}
