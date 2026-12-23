package uz.bytheway.identity.application;

import java.time.Clock;
import java.util.Optional;
import java.util.UUID;
import java.util.function.Consumer;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;
import uz.bytheway.identity.domain.Photo;
import uz.bytheway.identity.domain.PhotoRepository;
import uz.bytheway.identity.domain.User;
import uz.bytheway.identity.domain.UserRepository;
import uz.bytheway.shared.BusinessException;

/** Profil rasmi (F2). */
@Service
public class ProfilePhotoService {

    private final UserRepository users;
    private final PhotoRepository photos;
    private final PhotoEditor editor;
    private final TransactionTemplate transaction;
    private final Clock clock;

    ProfilePhotoService(
            UserRepository users,
            PhotoRepository photos,
            PhotoEditor editor,
            TransactionTemplate transaction,
            Clock clock) {
        this.users = users;
        this.photos = photos;
        this.editor = editor;
        this.transaction = transaction;
        this.clock = clock;
    }

    /** Rasmni ishlash vaqt oladi, shu payt baza ulanishi band turmasin. */
    public User change(UUID userId, byte[] original) {
        Photo photo = Photo.of(editor.toProfilePhoto(original), clock.instant());
        return replace(userId, user -> user.changePhoto(photos.save(photo)));
    }

    public User remove(UUID userId) {
        return replace(userId, User::removePhoto);
    }

    @Transactional(readOnly = true)
    public byte[] load(UUID photoId) {
        return photos.findById(photoId)
                .map(Photo::content)
                .orElseThrow(() -> notFound("PHOTO_NOT_FOUND", "Rasm topilmadi"));
    }

    /** Qulf tufayli bir vaqtda yuklangan ikki rasmdan biri egasiz qolmaydi. */
    private User replace(UUID userId, Consumer<User> change) {
        return transaction.execute(status -> {
            User user =
                    users.lock(userId)
                            .orElseThrow(
                                    () -> notFound("USER_NOT_FOUND", "Foydalanuvchi topilmadi"));
            Optional<UUID> replaced = Optional.ofNullable(user.photoId());
            change.accept(user);
            replaced.ifPresent(photos::deleteById);
            return user;
        });
    }

    private static BusinessException notFound(String code, String message) {
        return new BusinessException(BusinessException.Kind.NOT_FOUND, code, message);
    }
}
