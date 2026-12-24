package uz.bytheway.offer.application;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.offer.domain.Offer;
import uz.bytheway.offer.domain.OfferRepository;
import uz.bytheway.riderequest.Journey;
import uz.bytheway.riderequest.RideRequestApi;

@Service
public class OfferQueryService {

    private final OfferRepository offers;
    private final IdentityApi identity;
    private final RideRequestApi rideRequests;
    private final Clock clock;

    OfferQueryService(
            OfferRepository offers,
            IdentityApi identity,
            RideRequestApi rideRequests,
            Clock clock) {
        this.offers = offers;
        this.identity = identity;
        this.rideRequests = rideRequests;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public Page<OfferView> list(UUID userId, Pageable pageable) {
        return viewsOf(offers.findByParticipant(userId, pageable), userId);
    }

    /** Bitta e'lonning takliflari. Birovning e'loni so'ralsa, ro'yxat bo'sh chiqadi. */
    @Transactional(readOnly = true)
    public Page<OfferView> listForRequest(UUID passengerId, UUID requestId, Pageable pageable) {
        return viewsOf(
                offers.findByPassengerIdAndRideRequestIdOrderByCreatedAtDescIdAsc(
                        passengerId, requestId, pageable),
                passengerId);
    }

    /** Bitta safarning takliflari. Birovning safari so'ralsa, ro'yxat bo'sh chiqadi. */
    @Transactional(readOnly = true)
    public Page<OfferView> listForTrip(UUID driverId, UUID tripId, Pageable pageable) {
        return viewsOf(
                offers.findByDriverIdAndTripIdOrderByCreatedAtDescIdAsc(driverId, tripId, pageable),
                driverId);
    }

    private Page<OfferView> viewsOf(Page<Offer> page, UUID userId) {
        Instant now = clock.instant();
        Map<UUID, UserSummary> users =
                identity.findUsers(
                        page.stream()
                                .map(offer -> offer.counterpartOf(userId))
                                .distinct()
                                .toList());
        Map<UUID, Journey> journeys =
                rideRequests.findJourneys(
                        page.stream()
                                .map(offer -> offer.subject().rideRequestId())
                                .distinct()
                                .toList());
        return page.map(offer ->
                OfferView.of(
                        offer,
                        userId,
                        users.get(offer.counterpartOf(userId)),
                        journeys.get(offer.subject().rideRequestId()),
                        now));
    }
}
