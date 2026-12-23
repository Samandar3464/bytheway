package uz.bytheway.identity.web;

import java.time.Duration;
import java.util.UUID;
import org.springframework.http.CacheControl;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.identity.application.ProfilePhotoService;

/** Rasm ID'si tasodifiy va faqat ismi ko'ringan odamniki beriladi. */
@RestController
@RequestMapping("/api/v1/photos")
class PhotoController {

    private static final Duration CACHE_TIME = Duration.ofDays(30);

    private final ProfilePhotoService photos;

    PhotoController(ProfilePhotoService photos) {
        this.photos = photos;
    }

    @GetMapping(value = "/{id}", produces = MediaType.IMAGE_JPEG_VALUE)
    ResponseEntity<byte[]> get(@PathVariable UUID id) {
        byte[] content = photos.load(id);
        return ResponseEntity.ok()
                .cacheControl(CacheControl.maxAge(CACHE_TIME).cachePrivate())
                .contentType(MediaType.IMAGE_JPEG)
                .body(content);
    }
}
