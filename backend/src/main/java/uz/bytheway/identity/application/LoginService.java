package uz.bytheway.identity.application;

import java.time.Clock;
import java.time.Duration;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;
import uz.bytheway.identity.domain.Language;
import uz.bytheway.identity.domain.LoginRequest;
import uz.bytheway.identity.domain.LoginRequestRepository;
import uz.bytheway.identity.domain.TelegramAccount;
import uz.bytheway.identity.domain.User;
import uz.bytheway.identity.domain.UserRepository;
import uz.bytheway.shared.BusinessException;

@Service
public class LoginService {

    private static final Duration DIRECT_CODE_WINDOW = Duration.ofDays(1);

    private final LoginBot bot;
    private final LoginMessages messages;
    private final LoginRequestRepository requests;
    private final UserRepository users;
    private final SessionService sessions;
    private final AuthProperties properties;
    private final TransactionTemplate transaction;
    private final Clock clock;

    LoginService(
            LoginBot bot,
            LoginMessages messages,
            LoginRequestRepository requests,
            UserRepository users,
            SessionService sessions,
            AuthProperties properties,
            TransactionTemplate transaction,
            Clock clock) {
        this.bot = bot;
        this.messages = messages;
        this.requests = requests;
        this.users = users;
        this.sessions = sessions;
        this.properties = properties;
        this.transaction = transaction;
        this.clock = clock;
    }

    /** Xabar tranzaksiyadan keyin yuboriladi, chunki u Telegram'ga tarmoq so'rovi. */
    public StartedLogin start(String phone) {
        String botName = bot.username().orElseThrow(LoginService::botUnavailable);
        OpenedRequest opened = transaction.execute(status -> open(phone));
        LoginRequest request = opened.request();
        boolean codeSent =
                opened.message()
                        .map(message -> bot.send(message.chatId(), message.text()))
                        .orElse(false);
        return new StartedLogin(
                request.id(),
                "https://t.me/" + botName + "?start=" + request.id(),
                codeSent,
                request.expiresAt());
    }

    /**
     * Noto'g'ri urinish ham saqlanishi kerak, shuning uchun xato tranzaksiyadan keyin tashlanadi.
     */
    public TokenPair confirm(UUID requestId, String code, Optional<Language> language) {
        Optional<TokenPair> tokens =
                transaction.execute(status -> tryCode(requestId, code, language));
        return tokens.orElseThrow(() ->
                new BusinessException(
                        BusinessException.Kind.INVALID, "LOGIN_CODE_INVALID", "Kod noto'g'ri"));
    }

    private OpenedRequest open(String phone) {
        Instant now = clock.instant();
        LoginRequest request =
                requests.save(LoginRequest.open(phone, now, properties.loginRequestTtl()));
        Optional<User> known =
                users.findFirstByPhoneOrderByCreatedAtDesc(phone)
                        .filter(user -> directCodeAllowed(user, now));
        return new OpenedRequest(request, known.map(user -> issueDirectCode(request, user)));
    }

    /**
     * Raqamni kim yozgani hali noma'lum: cheklov begona odam raqam egasiga xabar yog'dirishini va
     * kodni taxmin qilishini to'xtatadi. Cheklovdan keyin ham bot orqali kirsa bo'ladi.
     */
    private boolean directCodeAllowed(User user, Instant now) {
        users.lock(user.id());
        int sent =
                requests.countByPhoneAndSentDirectlyTrueAndCreatedAtAfter(
                        user.phone(), now.minus(DIRECT_CODE_WINDOW));
        return sent < properties.directCodesPerDay();
    }

    private BotMessage issueDirectCode(LoginRequest request, User user) {
        String code = LoginCodes.next();
        request.issueDirectCode(user.telegramAccount(), LoginCodes.hash(request.id(), code));
        return new BotMessage(
                user.telegramAccount().subject(), messages.code(code, user.language().locale()));
    }

    private Optional<TokenPair> tryCode(UUID requestId, String code, Optional<Language> language) {
        Instant now = clock.instant();
        LoginRequest request =
                requests.lock(requestId)
                        .filter(found -> found.isOpen(now, properties.maxCodeAttempts()))
                        .orElseThrow(LoginService::requestExpired);
        if (!request.tryCode(LoginCodes.hash(requestId, code), now)) {
            return Optional.empty();
        }
        return Optional.of(openSession(request.account(), language, now));
    }

    private TokenPair openSession(
            TelegramAccount account, Optional<Language> language, Instant now) {
        User user =
                users.findByTelegramSubject(account.subject())
                        .orElseGet(() -> users.save(User.register(account, now)));
        user.requireActive();
        user.refreshFrom(account);
        language.ifPresent(user::speak);
        if (properties.adminPhones().contains(account.phone())) {
            user.grantAdmin();
        }
        return sessions.open(user);
    }

    private static BusinessException botUnavailable() {
        return new BusinessException(
                BusinessException.Kind.UNAVAILABLE,
                "TELEGRAM_BOT_UNAVAILABLE",
                "Telegram bot hozir ishlamayapti");
    }

    private static BusinessException requestExpired() {
        return new BusinessException(
                BusinessException.Kind.CONFLICT,
                "LOGIN_REQUEST_EXPIRED",
                "Kirish so'rovi eskirgan, qaytadan boshlang");
    }

    private record BotMessage(String chatId, String text) {}

    private record OpenedRequest(LoginRequest request, Optional<BotMessage> message) {}
}
