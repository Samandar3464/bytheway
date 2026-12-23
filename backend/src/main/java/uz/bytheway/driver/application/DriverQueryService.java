package uz.bytheway.driver.application;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Collectors;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.driver.DriverApi;
import uz.bytheway.driver.VehicleSummary;
import uz.bytheway.driver.domain.DriverProfile;
import uz.bytheway.driver.domain.DriverProfileRepository;
import uz.bytheway.driver.domain.VehicleDetails;
import uz.bytheway.driver.domain.VerificationStatus;

@Service
class DriverQueryService implements DriverApi {

    private final DriverProfileRepository profiles;

    DriverQueryService(DriverProfileRepository profiles) {
        this.profiles = profiles;
    }

    @Override
    @Transactional(readOnly = true)
    public VehicleSummary requireCanPublish(UUID userId) {
        return profiles.findByUserId(userId)
                .filter(profile -> profile.status() == VerificationStatus.APPROVED)
                .map(DriverQueryService::summaryOf)
                .orElseThrow(DriverErrors::notApproved);
    }

    @Override
    @Transactional(readOnly = true)
    public Map<UUID, VehicleSummary> findVehicles(Collection<UUID> driverIds) {
        return profiles.findByUserIdIn(driverIds).stream()
                .collect(Collectors.toMap(DriverProfile::userId, DriverQueryService::summaryOf));
    }

    private static VehicleSummary summaryOf(DriverProfile profile) {
        VehicleDetails vehicle = profile.vehicle();
        return new VehicleSummary(
                profile.vehicleId(),
                vehicle.model(),
                vehicle.color(),
                vehicle.plate(),
                vehicle.seats());
    }
}
