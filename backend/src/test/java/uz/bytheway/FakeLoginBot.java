package uz.bytheway;

import java.util.Map;
import java.util.Optional;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import uz.bytheway.identity.application.LoginBot;

/** Telegram o'rnini bosadi: har suhbatga yozilgan oxirgi xabarni eslab qoladi. */
public class FakeLoginBot implements LoginBot {

    private static final Pattern CODE = Pattern.compile("\\b\\d{6}\\b");

    private final Map<String, String> lastMessages = new ConcurrentHashMap<>();
    private final Set<String> chatsWithPhoneButton = ConcurrentHashMap.newKeySet();
    private volatile boolean working = true;

    public void breakDown() {
        working = false;
    }

    public void repair() {
        working = true;
    }

    public String lastMessage(String chatId) {
        return lastMessages.get(chatId);
    }

    public boolean showsPhoneButton(String chatId) {
        return chatsWithPhoneButton.contains(chatId);
    }

    public String codeSentTo(String chatId) {
        Matcher code = CODE.matcher(lastMessage(chatId));
        if (!code.find()) {
            throw new AssertionError("Kod yuborilmagan: " + lastMessage(chatId));
        }
        return code.group();
    }

    @Override
    public Optional<String> username() {
        return working ? Optional.of("bytheway_test_bot") : Optional.empty();
    }

    @Override
    public boolean send(String chatId, String text) {
        lastMessages.put(chatId, text);
        chatsWithPhoneButton.remove(chatId);
        return true;
    }

    @Override
    public boolean askPhone(String chatId, String text, String buttonText) {
        lastMessages.put(chatId, text);
        chatsWithPhoneButton.add(chatId);
        return true;
    }
}
