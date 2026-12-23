package uz.bytheway.identity.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.Version;
import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import uz.bytheway.shared.BusinessException;

/**
 * Bitta kirish urinishi. Kod shu urinishga bog'langan, shuning uchun boshqa telefondan ochilgan
 * urinishga yaramaydi. Bazada kodning faqat xeshi turadi.
 */
@Entity
@Table(name = "login_requests")
public class LoginRequest {

    @Id private UUID id;
    private String phone;

    @Column(name = "telegram_subject")
    private String telegramSubject;

    @Column(name = "telegram_name")
    private String telegramName;

    @Column(name = "code_hash")
    private String codeHash;

    @Column(name = "sent_directly")
    private boolean sentDirectly;

    @Column(name = "failed_attempts")
    private int failedAttempts;

    @Column(name = "created_at")
    private Instant createdAt;

    @Column(name = "expires_at")
    private Instant expiresAt;

    @Column(name = "used_at")
    private Instant usedAt;

    @Version private Long version;

    protected LoginRequest() {}

    public static LoginRequest open(String phone, Instant now, Duration ttl) {
        LoginRequest request = new LoginRequest();
        request.id = UUID.randomUUID();
        request.phone = phone;
        request.createdAt = now;
        request.expiresAt = now.plus(ttl);
        return request;
    }

    /** Botda Start bosgan hisob. Raqam uniki ekani hali tasdiqlanmagan. */
    public void openedInBotBy(String subject) {
        telegramSubject = subject;
        codeHash = null;
    }

    public void issueCode(TelegramAccount account, String newCodeHash) {
        telegramSubject = account.subject();
        telegramName = account.name();
        codeHash = newCodeHash;
    }

    /** Raqam avval tasdiqlangan, shuning uchun kod botni ochmasdan yuboriladi. */
    public void issueDirectCode(TelegramAccount account, String newCodeHash) {
        issueCode(account, newCodeHash);
        sentDirectly = true;
    }

    public boolean isOpen(Instant now, int maxAttempts) {
        return usedAt == null && failedAttempts < maxAttempts && now.isBefore(expiresAt);
    }

    /** Kod to'g'ri bo'lsa, urinish yopiladi va kod ikkinchi marta ishlamaydi. */
    public boolean tryCode(String enteredCodeHash, Instant now) {
        if (codeHash == null || !codeHash.equals(enteredCodeHash)) {
            failedAttempts++;
            return false;
        }
        usedAt = now;
        return true;
    }

    public TelegramAccount account() {
        if (usedAt == null) {
            throw new BusinessException(
                    BusinessException.Kind.UNAUTHENTICATED,
                    "LOGIN_NOT_CONFIRMED",
                    "Kirish kod bilan tasdiqlanmagan");
        }
        return new TelegramAccount(telegramSubject, phone, telegramName);
    }

    public UUID id() {
        return id;
    }

    public String phone() {
        return phone;
    }

    public Instant expiresAt() {
        return expiresAt;
    }
}
