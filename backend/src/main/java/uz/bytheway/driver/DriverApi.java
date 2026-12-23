package uz.bytheway.driver;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;

/** Boshqa modullar haydovchi ma'lumotini faqat shu interfeys orqali oladi. */
public interface DriverApi {

    /** E'lon qilish huquqi faqat shu yerda tekshiriladi. */
    VehicleSummary requireCanPublish(UUID userId);

    Map<UUID, VehicleSummary> findVehicles(Collection<UUID> driverIds);
}
