package uz.bytheway.identity.application;

import java.util.List;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.context.event.EventListener;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.identity.application.UserModerationService.ModeratedUser;
import uz.bytheway.identity.domain.Role;
import uz.bytheway.identity.domain.User;
import uz.bytheway.identity.domain.UserRepository;
import uz.bytheway.shared.AdminActed;
import uz.bytheway.shared.AdminAction;
import uz.bytheway.shared.BusinessException;

/** Paneldan kim foydalanishi (F27). Moderatorni faqat bosh administrator tayinlaydi. */
@Service
public class AdministratorService {

    private static final Logger log = LoggerFactory.getLogger(AdministratorService.class);
    private static final List<Role> ADMINISTRATORS = List.of(Role.ADMIN, Role.MODERATOR);

    private final UserRepository users;
    private final AuthProperties properties;
    private final ApplicationEventPublisher events;

    AdministratorService(
            UserRepository users, AuthProperties properties, ApplicationEventPublisher events) {
        this.users = users;
        this.properties = properties;
        this.events = events;
    }

    /** Ro'yxatdan chiqarilgan odam qayta kirishini kutmaymiz: u hech qachon kirmasligi mumkin. */
    @EventListener(ApplicationReadyEvent.class)
    @Transactional
    public void revokeUnlisted() {
        int revoked = users.revokeAdminsExcept(properties.adminPhones());
        if (revoked > 0) {
            log.warn("ADMIN_PHONES da yo'q {} ta administratorning huquqi olindi", revoked);
        }
    }

    @Transactional(readOnly = true)
    public Page<ModeratedUser> list(Pageable pageable) {
        return users.findByRoleInOrderByRoleAscCreatedAtAscIdAsc(ADMINISTRATORS, pageable)
                .map(ModeratedUser::from);
    }

    @Transactional
    public ModeratedUser appoint(UUID adminId, UUID userId, String reason) {
        User user = lock(userId);
        user.appointModerator();
        return record(adminId, AdminAction.MODERATOR_APPOINTED, user, reason);
    }

    @Transactional
    public ModeratedUser dismiss(UUID adminId, UUID userId, String reason) {
        User user = lock(userId);
        user.dismissModerator();
        return record(adminId, AdminAction.MODERATOR_DISMISSED, user, reason);
    }

    private ModeratedUser record(UUID adminId, AdminAction action, User user, String reason) {
        events.publishEvent(new AdminActed(adminId, action, user.id(), user.id(), reason));
        return ModeratedUser.from(user);
    }

    private User lock(UUID userId) {
        return users.lock(userId)
                .orElseThrow(() ->
                        new BusinessException(
                                BusinessException.Kind.NOT_FOUND,
                                "USER_NOT_FOUND",
                                "Foydalanuvchi topilmadi"));
    }
}
