package uz.bytheway.trip.domain;

import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface SavedRouteRepository extends JpaRepository<SavedRoute, UUID> {

    Page<SavedRoute> findByDriverIdOrderByCreatedAtDescIdAsc(UUID driverId, Pageable pageable);

    /**
     * @return o'chirilgan yozuvlar soni
     */
    long deleteByIdAndDriverId(UUID id, UUID driverId);
}
