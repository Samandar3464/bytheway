package uz.bytheway.identity.application;

import java.time.Clock;
import java.time.Instant;
import java.time.LocalDate;
import java.util.UUID;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.identity.UserBlocked;
import uz.bytheway.identity.domain.Language;
import uz.bytheway.identity.domain.RefreshTokenRepository;
import uz.bytheway.identity.domain.Role;
import uz.bytheway.identity.domain.User;
import uz.bytheway.identity.domain.UserRepository;
import uz.bytheway.identity.domain.UserStatus;
import uz.bytheway.shared.BusinessException;

/** Administratorning foydalanuvchilar ustidagi amallari (F16). */
@Service
public class UserModerationService {

    private final UserRepository users;
    private final RefreshTokenRepository refreshTokens;
    private final ApplicationEventPublisher events;
    private final Clock clock;

    UserModerationService(
            UserRepository users,
            RefreshTokenRepository refreshTokens,
            ApplicationEventPublisher events,
            Clock clock) {
        this.users = users;
        this.refreshTokens = refreshTokens;
        this.events = events;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public Page<ModeratedUser> search(String text, Pageable pageable) {
        return users.search(text.strip(), pageable).map(ModeratedUser::from);
    }

    @Transactional(readOnly = true)
    public ModeratedUser get(UUID userId) {
        return users.findById(userId)
                .map(ModeratedUser::from)
                .orElseThrow(UserModerationService::notFound);
    }

    @Transactional
    public ModeratedUser block(UUID adminId, UUID userId, String reason) {
        User user = lock(userId);
        user.block(adminId, reason, clock.instant());
        refreshTokens.revokeAll(userId, clock.instant());
        events.publishEvent(new UserBlocked(userId));
        return ModeratedUser.from(user);
    }

    @Transactional
    public ModeratedUser unblock(UUID userId) {
        User user = lock(userId);
        user.unblock();
        return ModeratedUser.from(user);
    }

    private User lock(UUID userId) {
        return users.lock(userId).orElseThrow(UserModerationService::notFound);
    }

    private static BusinessException notFound() {
        return new BusinessException(
                BusinessException.Kind.NOT_FOUND, "USER_NOT_FOUND", "Foydalanuvchi topilmadi");
    }

    public record ModeratedUser(
            UUID id,
            String name,
            String phone,
            LocalDate birthDate,
            UUID photoId,
            Language language,
            Role role,
            UserStatus status,
            String blockReason,
            Instant blockedAt,
            Instant createdAt) {

        static ModeratedUser from(User user) {
            return new ModeratedUser(
                    user.id(),
                    user.fullName(),
                    user.phone(),
                    user.birthDate(),
                    user.photoId(),
                    user.language(),
                    user.role(),
                    user.status(),
                    user.blockReason(),
                    user.blockedAt(),
                    user.createdAt());
        }
    }
}
