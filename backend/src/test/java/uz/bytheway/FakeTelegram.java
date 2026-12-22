package uz.bytheway;

import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;
import uz.bytheway.identity.application.TelegramTokenVerifier;
import uz.bytheway.identity.domain.TelegramAccount;

/** Telegram o'rnini bosadi: test oldindan bergan tokenlarnigina taniydi. */
public class FakeTelegram implements TelegramTokenVerifier {

    private final Map<String, TelegramAccount> accounts = new ConcurrentHashMap<>();

    public String tokenFor(String subject, String phone) {
        String token = UUID.randomUUID().toString();
        accounts.put(token, new TelegramAccount(subject, phone, "Ali", null));
        return token;
    }

    @Override
    public TelegramAccount verify(String idToken) {
        return accounts.get(idToken);
    }
}
