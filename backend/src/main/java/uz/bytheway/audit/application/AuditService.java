package uz.bytheway.audit.application;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.Objects;
import java.util.UUID;
import java.util.stream.Stream;
import org.springframework.context.event.EventListener;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.audit.domain.AuditRecord;
import uz.bytheway.audit.domain.AuditRecordRepository;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.shared.AdminActed;
import uz.bytheway.shared.AdminAction;
import uz.bytheway.shared.OptionalFilter;

/** Administratorlar jurnali: kim, qachon, nima va nega qilgan (F26). */
@Service
public class AuditService {

    private final AuditRecordRepository entries;
    private final IdentityApi identity;
    private final Clock clock;

    AuditService(AuditRecordRepository entries, IdentityApi identity, Clock clock) {
        this.entries = entries;
        this.identity = identity;
        this.clock = clock;
    }

    /** Amal bilan bir tranzaksiyada: jurnalga yozilmasa, amal ham bekor bo'ladi. */
    @EventListener
    @Transactional(propagation = Propagation.MANDATORY)
    public void write(AdminActed acted) {
        entries.save(AuditRecord.of(acted, clock.instant()));
    }

    @Transactional(readOnly = true)
    public Page<AuditView> list(Filter filter, Pageable pageable) {
        Page<AuditRecord> page =
                entries.findAll(
                        Specification.allOf(
                                OptionalFilter.equal("action", filter.action()),
                                OptionalFilter.equal("personId", filter.personId())),
                        pageable);
        List<UUID> userIds =
                page.stream()
                        .flatMap(entry -> Stream.of(entry.adminId(), entry.personId()))
                        .filter(Objects::nonNull)
                        .distinct()
                        .toList();
        Map<UUID, UserSummary> users = identity.findUsers(userIds);
        return page.map(entry ->
                new AuditView(
                        entry.getId(),
                        entry.action(),
                        users.get(entry.adminId()),
                        entry.targetId(),
                        entry.personId() == null ? null : users.get(entry.personId()),
                        entry.reason(),
                        entry.change(),
                        entry.createdAt()));
    }

    public record Filter(AdminAction action, UUID personId) {}

    public record AuditView(
            UUID id,
            AdminAction action,
            UserSummary admin,
            UUID targetId,
            UserSummary person,
            String reason,
            String change,
            Instant createdAt) {}
}
