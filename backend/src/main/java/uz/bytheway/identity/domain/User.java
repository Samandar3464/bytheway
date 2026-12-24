package uz.bytheway.identity.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.Version;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import uz.bytheway.shared.BusinessException;

@Entity
@Table(name = "users")
public class User {

    @Id private UUID id;

    @Column(name = "telegram_subject")
    private String telegramSubject;

    private String phone;

    /** Ro'yxatdan o'tib bo'lguncha Telegram'dagi ism turadi. */
    private String name;

    @Column(name = "last_name")
    private String lastName;

    @Column(name = "birth_date")
    private LocalDate birthDate;

    @Column(name = "photo_id")
    private UUID photoId;

    @Enumerated(EnumType.STRING)
    private Language language;

    @Enumerated(EnumType.STRING)
    private Role role;

    @Enumerated(EnumType.STRING)
    private UserStatus status;

    @Column(name = "created_at")
    private Instant createdAt;

    @Column(name = "block_reason")
    private String blockReason;

    @Column(name = "blocked_by")
    private UUID blockedBy;

    @Column(name = "blocked_at")
    private Instant blockedAt;

    @Version private Long version;

    protected User() {}

    public static User register(TelegramAccount account, Instant now) {
        User user = new User();
        user.id = UUID.randomUUID();
        user.telegramSubject = account.subject();
        user.phone = account.phone();
        user.name = account.name();
        user.language = Language.UZ;
        user.role = Role.USER;
        user.status = UserStatus.ACTIVE;
        user.createdAt = now;
        return user;
    }

    /** Ism yangilanmaydi, chunki foydalanuvchi uni ilovada o'zgartirgan bo'lishi mumkin. */
    public void refreshFrom(TelegramAccount account) {
        phone = account.phone();
    }

    public void updateDetails(PersonalDetails details) {
        name = details.firstName().strip();
        lastName = details.lastName().strip();
        birthDate = details.birthDate();
        language = details.language();
    }

    public void speak(Language newLanguage) {
        language = newLanguage;
    }

    public void changePhoto(Photo photo) {
        photoId = photo.id();
    }

    public void removePhoto() {
        photoId = null;
    }

    /** Bosh administrator huquqi faqat sozlamadan keladi, undan chiqarilsa, yo'qoladi. */
    public void syncAdmin(boolean listed) {
        if (listed) {
            role = Role.ADMIN;
        } else if (role == Role.ADMIN) {
            role = Role.USER;
        }
    }

    public void appointModerator() {
        requireActive();
        if (role != Role.USER) {
            throw conflict("ALREADY_ADMINISTRATOR", "Bu odam allaqachon administrator");
        }
        role = Role.MODERATOR;
    }

    public void dismissModerator() {
        if (role != Role.MODERATOR) {
            throw conflict("NOT_MODERATOR", "Bu odam moderator emas");
        }
        role = Role.USER;
    }

    public void block(UUID adminId, String reason, Instant now) {
        if (role != Role.USER) {
            throw conflict("ADMIN_CANNOT_BE_BLOCKED", "Administratorni bloklab bo'lmaydi");
        }
        if (status == UserStatus.BLOCKED) {
            throw conflict("USER_ALREADY_BLOCKED", "Foydalanuvchi allaqachon bloklangan");
        }
        status = UserStatus.BLOCKED;
        blockReason = reason.strip();
        blockedBy = adminId;
        blockedAt = now;
    }

    public void unblock() {
        status = UserStatus.ACTIVE;
        blockReason = null;
        blockedBy = null;
        blockedAt = null;
    }

    private static BusinessException conflict(String code, String message) {
        return new BusinessException(BusinessException.Kind.CONFLICT, code, message);
    }

    public void requireActive() {
        if (status == UserStatus.BLOCKED) {
            throw new BusinessException(
                    BusinessException.Kind.FORBIDDEN, "USER_BLOCKED", "Foydalanuvchi bloklangan");
        }
    }

    public TelegramAccount telegramAccount() {
        return new TelegramAccount(telegramSubject, phone, name);
    }

    public UUID id() {
        return id;
    }

    public String phone() {
        return phone;
    }

    public String firstName() {
        return name;
    }

    /** Ro'yxatdan o'tib bo'lmagan bo'lsa, {@code null}. */
    public String lastName() {
        return lastName;
    }

    /** Ro'yxatdan o'tib bo'lmagan bo'lsa, {@code null}. */
    public LocalDate birthDate() {
        return birthDate;
    }

    public String fullName() {
        return lastName == null ? name : name + " " + lastName;
    }

    /** Rasm qo'yilmagan bo'lsa, {@code null}. */
    public UUID photoId() {
        return photoId;
    }

    public Language language() {
        return language;
    }

    public Role role() {
        return role;
    }

    public UserStatus status() {
        return status;
    }

    public String blockReason() {
        return blockReason;
    }

    public Instant blockedAt() {
        return blockedAt;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
