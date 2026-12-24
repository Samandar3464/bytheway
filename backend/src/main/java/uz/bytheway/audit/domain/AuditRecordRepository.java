package uz.bytheway.audit.domain;

import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.data.repository.Repository;

/** O'zgartirish va o'chirish metodi ataylab yo'q. */
public interface AuditRecordRepository extends Repository<AuditRecord, UUID> {

    AuditRecord save(AuditRecord entry);

    Page<AuditRecord> findAll(Specification<AuditRecord> filter, Pageable pageable);
}
