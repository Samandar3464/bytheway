package uz.bytheway.riderequest.application;

import java.time.Clock;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.riderequest.domain.SavedRequest;
import uz.bytheway.riderequest.domain.SavedRequestRepository;
import uz.bytheway.shared.GeoPoint;

@Service
public class SavedRequestService {

    private final SavedRequestRepository templates;
    private final Clock clock;

    SavedRequestService(SavedRequestRepository templates, Clock clock) {
        this.templates = templates;
        this.clock = clock;
    }

    @Transactional
    public SavedRequestView save(
            UUID passengerId,
            String name,
            GeoPoint pickup,
            GeoPoint dropoff,
            int partySize,
            long pricePerPerson) {
        SavedRequest template =
                SavedRequest.create(
                        passengerId,
                        name,
                        pickup,
                        dropoff,
                        partySize,
                        pricePerPerson,
                        clock.instant());
        return SavedRequestView.from(templates.save(template));
    }

    @Transactional(readOnly = true)
    public Page<SavedRequestView> list(UUID passengerId, Pageable pageable) {
        return templates
                .findByPassengerIdOrderByCreatedAtDescIdAsc(passengerId, pageable)
                .map(SavedRequestView::from);
    }

    @Transactional
    public void delete(UUID passengerId, UUID templateId) {
        if (templates.deleteByIdAndPassengerId(templateId, passengerId) == 0) {
            throw RideRequestErrors.savedRequestNotFound();
        }
    }

    public record SavedRequestView(
            UUID id,
            String name,
            GeoPoint pickup,
            GeoPoint dropoff,
            int partySize,
            long pricePerPerson) {

        private static SavedRequestView from(SavedRequest template) {
            return new SavedRequestView(
                    template.getId(),
                    template.name(),
                    template.pickup(),
                    template.dropoff(),
                    template.partySize(),
                    template.pricePerPerson());
        }
    }
}
