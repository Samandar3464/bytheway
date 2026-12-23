package uz.bytheway.trip.domain;

import java.util.Optional;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface TripRepository extends JpaRepository<Trip, UUID> {

    Page<Trip> findByDriverIdOrderByDepartAtDescIdAsc(UUID driverId, Pageable pageable);

    Optional<Trip> findByIdAndDriverId(UUID id, UUID driverId);
}
