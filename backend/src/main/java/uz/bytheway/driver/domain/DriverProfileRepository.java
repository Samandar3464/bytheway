package uz.bytheway.driver.domain;

import java.util.Collection;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;

public interface DriverProfileRepository extends JpaRepository<DriverProfile, UUID> {

    @EntityGraph(attributePaths = "vehicle")
    Optional<DriverProfile> findByUserId(UUID userId);

    @EntityGraph(attributePaths = "vehicle")
    Page<DriverProfile> findByStatusOrderBySubmittedAtAscIdAsc(
            VerificationStatus status, Pageable pageable);

    @EntityGraph(attributePaths = "vehicle")
    List<DriverProfile> findByUserIdIn(Collection<UUID> userIds);
}
