package uz.bytheway.identity.application;

import java.util.List;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.MessageSource;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;
import uz.bytheway.identity.AdminMessenger;
import uz.bytheway.identity.domain.Role;
import uz.bytheway.identity.domain.User;
import uz.bytheway.identity.domain.UserRepository;
import uz.bytheway.identity.domain.UserStatus;

@Component
class BotAdminMessenger implements AdminMessenger {

    private static final Logger log = LoggerFactory.getLogger(BotAdminMessenger.class);

    private final UserRepository users;
    private final LoginBot bot;
    private final MessageSource messages;

    BotAdminMessenger(UserRepository users, LoginBot bot, MessageSource messages) {
        this.users = users;
        this.bot = bot;
        this.messages = messages;
    }

    @Async
    @Override
    public void send(String messageKey, Object... arguments) {
        List<User> admins = users.findByRoleAndStatus(Role.ADMIN, UserStatus.ACTIVE);
        long received =
                admins.stream().filter(admin -> sendTo(admin, messageKey, arguments)).count();
        if (received == 0) {
            log.error("Xabar hech bir administratorga yetmadi: {}", messageKey);
        }
    }

    private boolean sendTo(User admin, String messageKey, Object... arguments) {
        String text = messages.getMessage(messageKey, arguments, admin.language().locale());
        return bot.send(admin.telegramAccount().subject(), text);
    }
}
