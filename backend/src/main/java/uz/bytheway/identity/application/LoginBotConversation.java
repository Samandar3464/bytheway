package uz.bytheway.identity.application;

import java.time.Clock;
import java.util.Optional;
import java.util.UUID;
import java.util.function.Function;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;
import uz.bytheway.identity.domain.LoginRequest;
import uz.bytheway.identity.domain.LoginRequestRepository;
import uz.bytheway.identity.domain.TelegramAccount;

/** Botdagi suhbat: Start, raqamni ulashish, kod. Javoblar tranzaksiyadan keyin yuboriladi. */
@Service
public class LoginBotConversation {

    private final LoginBot bot;
    private final LoginMessages messages;
    private final LoginRequestRepository requests;
    private final AuthProperties properties;
    private final TransactionTemplate transaction;
    private final Clock clock;

    LoginBotConversation(
            LoginBot bot,
            LoginMessages messages,
            LoginRequestRepository requests,
            AuthProperties properties,
            TransactionTemplate transaction,
            Clock clock) {
        this.bot = bot;
        this.messages = messages;
        this.requests = requests;
        this.properties = properties;
        this.transaction = transaction;
        this.clock = clock;
    }

    /** {@code requestId} ilovadagi havola bilan keladi. */
    public void started(BotUser user, UUID requestId) {
        boolean opened = transaction.execute(status -> openInBot(user, requestId));
        if (!opened) {
            anythingElse(user);
            return;
        }
        askPhone(user, messages.askPhone(user.language()));
    }

    /**
     * @param contactOwnerId ulashilgan raqam egasining ID'si. Odam birovning kontaktini ham
     *     yuborishi mumkin, uning raqami tasdiq bo'lmaydi
     */
    public void contactShared(BotUser user, String contactOwnerId, String phone) {
        if (!user.id().equals(contactOwnerId)) {
            askPhone(user, messages.foreignContact(user.language()));
            return;
        }
        String reply = transaction.execute(status -> replyToPhone(user, phone));
        bot.send(user.id(), reply);
    }

    public void anythingElse(BotUser user) {
        bot.send(user.id(), messages.startInApp(user.language()));
    }

    private void askPhone(BotUser user, String text) {
        bot.askPhone(user.id(), text, messages.sharePhoneButton(user.language()));
    }

    private boolean openInBot(BotUser user, UUID requestId) {
        Optional<LoginRequest> request = requests.lock(requestId).filter(this::isOpen);
        request.ifPresent(found -> found.openedInBotBy(user.id()));
        return request.isPresent();
    }

    private String replyToPhone(BotUser user, String phone) {
        Function<LoginRequest, String> reply =
                request ->
                        request.phone().equals(phone)
                                ? issueCode(request, user)
                                : messages.otherPhone(user.language());
        return requests.findFirstByTelegramSubjectOrderByCreatedAtDesc(user.id())
                .filter(this::isOpen)
                .map(reply)
                .orElseGet(() -> messages.startInApp(user.language()));
    }

    private String issueCode(LoginRequest request, BotUser user) {
        String code = LoginCodes.next();
        request.issueCode(
                new TelegramAccount(user.id(), request.phone(), user.name()),
                LoginCodes.hash(request.id(), code));
        return messages.code(code, user.language());
    }

    private boolean isOpen(LoginRequest request) {
        return request.isOpen(clock.instant(), properties.maxCodeAttempts());
    }
}
