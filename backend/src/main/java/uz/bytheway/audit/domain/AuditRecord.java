package uz.bytheway.audit.domain;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;
import org.springframework.data.domain.Persistable;
import uz.bytheway.shared.AdminActed;
import uz.bytheway.shared.AdminAction;

/** Jurnaldagi yozuv. Yozilgach o'zgarmaydi va o'chirilmaydi. */
@Entity
@Table(name = "admin_actions")
public class AuditRecord implements Persistable<UUID> {

    @Id private UUID id;

    @Column(name = "admin_id")
    private UUID adminId;

    @Enumerated(EnumType.STRING)
    private AdminAction action;

    @Column(name = "target_id")
    private UUID targetId;

    @Column(name = "person_id")
    private UUID personId;

    private String reason;

    private String change;

    @Column(name = "created_at")
    private Instant createdAt;

    protected AuditRecord() {}

    public static AuditRecord of(AdminActed acted, Instant now) {
        AuditRecord entry = new AuditRecord();
        entry.id = UUID.randomUUID();
        entry.adminId = acted.adminId();
        entry.action = acted.action();
        entry.targetId = acted.targetId();
        entry.personId = acted.personId();
        entry.reason = acted.reason() == null ? null : acted.reason().strip();
        entry.change = acted.change();
        entry.createdAt = now;
        return entry;
    }

    @Override
    public UUID getId() {
        return id;
    }

    /** Yozuv faqat qo'shiladi, saqlashdan oldin bazadan qidirish kerak emas. */
    @Override
    public boolean isNew() {
        return true;
    }

    public UUID adminId() {
        return adminId;
    }

    public AdminAction action() {
        return action;
    }

    /** Sozlama o'zgarganda {@code null}. */
    public UUID targetId() {
        return targetId;
    }

    /** Amal ikki tomonga birdek tegishli bo'lsa, {@code null}. */
    public UUID personId() {
        return personId;
    }

    /** Sababi so'ralmagan bo'lsa, {@code null}. */
    public String reason() {
        return reason;
    }

    /** Sozlamaning nomi, eski va yangi qiymati. Boshqa amalda {@code null}. */
    public String change() {
        return change;
    }

    public Instant createdAt() {
        return createdAt;
    }
}
