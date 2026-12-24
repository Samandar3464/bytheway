package uz.bytheway.riderequest.application;

import java.time.Clock;
import java.time.Instant;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.riderequest.domain.RideRequest;
import uz.bytheway.riderequest.domain.RideRequestRepository;
import uz.bytheway.riderequest.domain.RideRequestStatus;
import uz.bytheway.shared.OptionalFilter;
import uz.bytheway.shared.RecentDays;
import uz.bytheway.shared.RecentDays.Day;

/** Administrator hamma yo'lovchining e'lonlarini ko'radi (F25). */
@Service
public class RideRequestOversightService {

    private final RideRequestRepository requests;
    private final IdentityApi identity;
    private final Clock clock;

    RideRequestOversightService(RideRequestRepository requests, IdentityApi identity, Clock clock) {
        this.requests = requests;
        this.identity = identity;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public Page<OverseenRequest> list(
            RideRequestStatus status, UUID passengerId, Pageable pageable) {
        Page<RideRequest> page =
                requests.findAll(
                        Specification.allOf(
                                OptionalFilter.equal("status", status),
                                OptionalFilter.equal("passengerId", passengerId)),
                        pageable);
        return viewsOf(page);
    }

    @Transactional(readOnly = true)
    public OverseenRequest get(UUID requestId) {
        RideRequest request = requests.findById(requestId).orElseThrow(RideRequestErrors::notFound);
        return viewsOf(new PageImpl<>(List.of(request))).getContent().getFirst();
    }

    /**
     * Bosh sahifadagi grafik uchun kunlik yo'lovchi e'lonlari, keyin bekor qilingani ham sanaladi
     * (F28).
     */
    @Transactional(readOnly = true)
    public List<Day> daily(int days) {
        RecentDays recent = RecentDays.last(days, clock);
        return recent.fill(requests.countByDay(RecentDays.ZONE, recent.start()));
    }

    private Page<OverseenRequest> viewsOf(Page<RideRequest> page) {
        Map<UUID, UserSummary> users =
                identity.findUsers(page.stream().map(RideRequest::passengerId).distinct().toList());
        Instant now = clock.instant();
        return page.map(request ->
                new OverseenRequest(
                        RideRequestView.from(request, now),
                        users.get(request.passengerId()),
                        request.createdAt()));
    }

    public record OverseenRequest(
            RideRequestView request, UserSummary passenger, Instant createdAt) {}
}
