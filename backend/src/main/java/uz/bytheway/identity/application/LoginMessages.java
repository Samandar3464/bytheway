package uz.bytheway.identity.application;

import java.util.Locale;
import org.springframework.context.MessageSource;
import org.springframework.stereotype.Component;

/** Bot yozadigan matnlar. */
@Component
class LoginMessages {

    private final MessageSource messages;

    LoginMessages(MessageSource messages) {
        this.messages = messages;
    }

    String code(String code, Locale language) {
        return messages.getMessage("login.code", new Object[] {code}, language);
    }

    String askPhone(Locale language) {
        return text("login.askPhone", language);
    }

    String sharePhoneButton(Locale language) {
        return text("login.sharePhone", language);
    }

    String startInApp(Locale language) {
        return text("login.startInApp", language);
    }

    String foreignContact(Locale language) {
        return text("login.foreignContact", language);
    }

    String otherPhone(Locale language) {
        return text("login.otherPhone", language);
    }

    private String text(String key, Locale language) {
        return messages.getMessage(key, null, language);
    }
}
