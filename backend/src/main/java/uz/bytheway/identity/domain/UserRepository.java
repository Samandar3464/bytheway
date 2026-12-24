package uz.bytheway.identity.domain;

import jakarta.persistence.LockModeType;
import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

public interface UserRepository extends JpaRepository<User, UUID> {

    Optional<User> findByTelegramSubject(String telegramSubject);

    /** Raqam boshqa odamga o'tgan bo'lishi mumkin, shuning uchun eng yangi hisob olinadi. */
    Optional<User> findFirstByPhoneOrderByCreatedAtDesc(String phone);

    List<User> findByRoleAndStatus(Role role, UserStatus status);

    @Query("select user.role from User user where user.id = :id and user.status = :status")
    Optional<Role> findRole(UUID id, UserStatus status);

    Page<User> findByRoleInOrderByRoleAscCreatedAtAscIdAsc(
            Collection<Role> roles, Pageable pageable);

    @Modifying
    @Query(
            """
            update versioned User user
            set user.role = uz.bytheway.identity.domain.Role.USER
            where user.role = uz.bytheway.identity.domain.Role.ADMIN
              and user.phone not in :adminPhones
            """)
    int revokeAdminsExcept(Collection<String> adminPhones);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select user from User user where user.id = :id")
    Optional<User> lock(UUID id);

    @Query(
            """
            select user from User user
            where (:status is null or user.status = :status)
              and (locate(lower(:text), lower(concat(user.name, ' ', coalesce(user.lastName, '')))) > 0
               or locate(:text, user.phone) > 0)
            order by user.createdAt desc, user.id
            """)
    Page<User> search(String text, UserStatus status, Pageable pageable);
}
