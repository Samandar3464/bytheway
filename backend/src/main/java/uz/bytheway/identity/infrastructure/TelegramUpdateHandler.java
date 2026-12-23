package uz.bytheway.identity.infrastructure;

import java.util.Locale;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import org.springframework.stereotype.Component;
import uz.bytheway.identity.application.BotUser;
import uz.bytheway.identity.application.LoginBotConversation;
import uz.bytheway.identity.domain.Language;
import uz.bytheway.identity.infrastructure.TelegramUpdate.Contact;
import uz.bytheway.identity.infrastructure.TelegramUpdate.Message;
import uz.bytheway.identity.infrastructure.TelegramUpdate.Sender;

/** Telegram xabarini kirish suhbatidagi qadamga aylantiradi. */
@Component
class TelegramUpdateHandler {

    private static final Pattern START_FROM_APP =
            Pattern.compile("/start ([0-9a-f]{8}(?:-[0-9a-f]{4}){3}-[0-9a-f]{12})");
    private static final int MAX_NAME_LENGTH = 100;

    private final LoginBotConversation conversation;

    TelegramUpdateHandler(LoginBotConversation conversation) {
        this.conversation = conversation;
    }

    void handle(TelegramUpdate update) {
        Message message = update.message();
        if (message == null || message.from() == null || !isPrivate(message)) {
            return;
        }
        BotUser user = userOf(message.from());
        if (message.contact() != null) {
            shareContact(user, message.contact());
            return;
        }
        Matcher start = START_FROM_APP.matcher(message.text() == null ? "" : message.text());
        if (start.matches()) {
            conversation.started(user, UUID.fromString(start.group(1)));
        } else {
            conversation.anythingElse(user);
        }
    }

    /** Guruhda yozilgan kodni boshqalar ham ko'radi. */
    private static boolean isPrivate(Message message) {
        return message.chat() != null && "private".equals(message.chat().type());
    }

    private void shareContact(BotUser user, Contact contact) {
        String owner = contact.userId() == null ? "" : contact.userId().toString();
        String phone = "+" + String.valueOf(contact.phoneNumber()).replaceAll("\\D", "");
        conversation.contactShared(user, owner, phone);
    }

    private static BotUser userOf(Sender sender) {
        return new BotUser(String.valueOf(sender.id()), nameOf(sender), languageOf(sender));
    }

    private static String nameOf(Sender sender) {
        String lastName = sender.lastName() == null ? "" : " " + sender.lastName();
        String name = (sender.firstName() + lastName).strip();
        if (name.isEmpty()) {
            return "Foydalanuvchi";
        }
        return name.length() <= MAX_NAME_LENGTH ? name : name.substring(0, MAX_NAME_LENGTH);
    }

    private static Locale languageOf(Sender sender) {
        return "ru".equals(sender.languageCode()) ? Language.RU.locale() : Language.UZ.locale();
    }
}
