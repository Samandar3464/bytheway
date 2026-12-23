package uz.bytheway.identity.domain;

import jakarta.persistence.LockModeType;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

public interface LoginRequestRepository extends JpaRepository<LoginRequest, UUID> {

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select r from LoginRequest r where r.id = :id")
    Optional<LoginRequest> lock(UUID id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    Optional<LoginRequest> findFirstByTelegramSubjectOrderByCreatedAtDesc(String telegramSubject);

    int countByPhoneAndSentDirectlyTrueAndCreatedAtAfter(String phone, Instant since);

    @Modifying
    @Query("delete from LoginRequest r where r.createdAt < :threshold")
    void deleteCreatedBefore(Instant threshold);
}
