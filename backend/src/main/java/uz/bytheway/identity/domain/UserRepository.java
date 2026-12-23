package uz.bytheway.identity.domain;

import jakarta.persistence.LockModeType;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;

public interface UserRepository extends JpaRepository<User, UUID> {

    Optional<User> findByTelegramSubject(String telegramSubject);

    /** Raqam boshqa odamga o'tgan bo'lishi mumkin, shuning uchun eng yangi hisob olinadi. */
    Optional<User> findFirstByPhoneOrderByCreatedAtDesc(String phone);

    List<User> findByRoleAndStatus(Role role, UserStatus status);

    boolean existsByIdAndStatus(UUID id, UserStatus status);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select user from User user where user.id = :id")
    Optional<User> lock(UUID id);

    @Query(
            """
            select user from User user
            where locate(lower(:text), lower(concat(user.name, ' ', coalesce(user.lastName, '')))) > 0
               or locate(:text, user.phone) > 0
            order by user.createdAt desc, user.id
            """)
    Page<User> search(String text, Pageable pageable);
}
