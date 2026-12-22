package uz.bytheway.identity.application;

import java.time.Clock;
import java.time.Instant;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionTemplate;
import uz.bytheway.identity.domain.TelegramAccount;
import uz.bytheway.identity.domain.User;
import uz.bytheway.identity.domain.UserRepository;
import uz.bytheway.shared.BusinessException;

@Service
public class LoginService {

    private final TelegramTokenVerifier verifier;
    private final UsedLoginTokens usedTokens;
    private final UserRepository users;
    private final SessionService sessions;
    private final AuthProperties properties;
    private final TransactionTemplate transaction;
    private final Clock clock;

    LoginService(
            TelegramTokenVerifier verifier,
            UsedLoginTokens usedTokens,
            UserRepository users,
            SessionService sessions,
            AuthProperties properties,
            TransactionTemplate transaction,
            Clock clock) {
        this.verifier = verifier;
        this.usedTokens = usedTokens;
        this.users = users;
        this.sessions = sessions;
        this.properties = properties;
        this.transaction = transaction;
        this.clock = clock;
    }

    /**
     * Token tranzaksiyadan tashqarida tekshiriladi, chunki u Telegram kalitlarini tarmoqdan olishi
     * mumkin.
     */
    public TokenPair login(String idToken) {
        TelegramAccount account = verifier.verify(idToken);
        return transaction.execute(status -> openSession(idToken, account));
    }

    private TokenPair openSession(String idToken, TelegramAccount account) {
        Instant now = clock.instant();
        if (!usedTokens.markUsed(TokenHasher.sha256(idToken), now)) {
            throw new BusinessException(
                    BusinessException.Kind.UNAUTHENTICATED,
                    "TELEGRAM_TOKEN_USED",
                    "Telegram tokeni allaqachon ishlatilgan");
        }
        User user =
                users.findByTelegramSubject(account.subject())
                        .orElseGet(() -> users.save(User.register(account, now)));
        user.requireActive();
        user.refreshFrom(account);
        if (properties.adminPhones().contains(account.phone())) {
            user.grantAdmin();
        }
        return sessions.open(user);
    }
}
