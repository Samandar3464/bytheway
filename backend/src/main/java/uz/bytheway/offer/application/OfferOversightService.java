package uz.bytheway.offer.application;

import java.time.Clock;
import java.time.Instant;
import java.util.Map;
import java.util.UUID;
import java.util.stream.Stream;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.domain.Specification;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.identity.IdentityApi;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.offer.domain.Offer;
import uz.bytheway.offer.domain.OfferRepository;
import uz.bytheway.offer.domain.OfferStatus;
import uz.bytheway.offer.domain.OfferSubject;
import uz.bytheway.offer.domain.Side;
import uz.bytheway.shared.OptionalFilter;

/** Administrator narx kelishuvi qanday borganini ko'radi (F25). */
@Service
public class OfferOversightService {

    private final OfferRepository offers;
    private final IdentityApi identity;
    private final Clock clock;

    OfferOversightService(OfferRepository offers, IdentityApi identity, Clock clock) {
        this.offers = offers;
        this.identity = identity;
        this.clock = clock;
    }

    @Transactional(readOnly = true)
    public Page<OverseenOffer> list(UUID tripId, UUID rideRequestId, Pageable pageable) {
        Page<Offer> page =
                offers.findAll(
                        Specification.allOf(
                                OptionalFilter.equal("tripId", tripId),
                                OptionalFilter.equal("rideRequestId", rideRequestId)),
                        pageable);
        Map<UUID, UserSummary> users =
                identity.findUsers(
                        page.stream()
                                .map(Offer::subject)
                                .flatMap(found -> Stream.of(found.driverId(), found.passengerId()))
                                .distinct()
                                .toList());
        Instant now = clock.instant();
        return page.map(offer -> OverseenOffer.of(offer, users, now));
    }

    public record OverseenOffer(
            UUID id,
            OfferStatus status,
            UserSummary driver,
            UserSummary passenger,
            Side proposedBy,
            long pricePerPerson,
            Instant createdAt) {

        static OverseenOffer of(Offer offer, Map<UUID, UserSummary> users, Instant now) {
            OfferSubject subject = offer.subject();
            return new OverseenOffer(
                    offer.id(),
                    offer.statusAt(now),
                    users.get(subject.driverId()),
                    users.get(subject.passengerId()),
                    offer.proposedBy(),
                    offer.pricePerPerson(),
                    offer.createdAt());
        }
    }
}
