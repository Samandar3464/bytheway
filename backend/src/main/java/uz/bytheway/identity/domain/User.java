package uz.bytheway.identity.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.Version;
import java.time.Instant;
import java.util.UUID;
import uz.bytheway.shared.BusinessException;

@Entity
@Table(name = "users")
public class User {

    @Id private UUID id;

    @Column(name = "telegram_subject")
    private String telegramSubject;

    private String phone;
    private String name;

    @Column(name = "photo_url")
    private String photoUrl;

    @Enumerated(EnumType.STRING)
    private Language language;

    @Enumerated(EnumType.STRING)
    private Role role;

    @Enumerated(EnumType.STRING)
    private UserStatus status;

    @Column(name = "created_at")
    private Instant createdAt;

    @Version private Long version;

    protected User() {}

    public static User register(TelegramAccount account, Instant now) {
        User user = new User();
        user.id = UUID.randomUUID();
        user.telegramSubject = account.subject();
        user.phone = account.phone();
        user.name = account.name();
        user.photoUrl = account.photoUrl();
        user.language = Language.UZ;
        user.role = Role.USER;
        user.status = UserStatus.ACTIVE;
        user.createdAt = now;
        return user;
    }

    /** Ism yangilanmaydi, chunki foydalanuvchi uni ilovada o'zgartirgan bo'lishi mumkin. */
    public void refreshFrom(TelegramAccount account) {
        phone = account.phone();
        photoUrl = account.photoUrl();
    }

    public void updateProfile(String newName, Language newLanguage) {
        name = newName.strip();
        language = newLanguage;
    }

    public void grantAdmin() {
        role = Role.ADMIN;
    }

    public void requireActive() {
        if (status == UserStatus.BLOCKED) {
            throw new BusinessException(
                    BusinessException.Kind.FORBIDDEN, "USER_BLOCKED", "Foydalanuvchi bloklangan");
        }
    }

    public UUID id() {
        return id;
    }

    public String phone() {
        return phone;
    }

    public String name() {
        return name;
    }

    public String photoUrl() {
        return photoUrl;
    }

    public Language language() {
        return language;
    }

    public Role role() {
        return role;
    }
}
