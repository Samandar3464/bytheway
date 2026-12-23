package uz.bytheway.riderequest;

import java.util.Collection;
import java.util.List;
import java.util.Map;
import java.util.UUID;

/** Boshqa modullar yo'lovchi e'loniga faqat shu interfeys orqali murojaat qiladi. */
public interface RideRequestApi {

    /** Faqat egasiga va faqat ochiq e'lonni beradi. */
    OpenRideRequest requireOpen(UUID requestId, UUID passengerId);

    /** Haydovchi yo'lidagi ochiq e'lonlar, yo'lga eng yaqini birinchi. */
    List<PassengerCandidate> findAlong(DriverRoute driver, int limit);

    Map<UUID, Journey> findJourneys(Collection<UUID> requestIds);

    /** Chaqiruvchining tranzaksiyasida qulflaydi. Safar bundan oldin qulflangan bo'lishi shart. */
    OpenRideRequest lockOpen(UUID requestId);

    void markMatched(UUID requestId);
}
