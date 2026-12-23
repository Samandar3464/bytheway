package uz.bytheway.offer.application;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.offer.domain.Offer;
import uz.bytheway.offer.domain.OfferStatus;
import uz.bytheway.offer.domain.OfferSubject;
import uz.bytheway.riderequest.Journey;
import uz.bytheway.shared.GeoPoint;

/**
 * Telefon raqami bu yerda yo'q, u faqat kelishuvda ko'rinadi.
 *
 * @param proposedByMe {@code false} bo'lsa, javob berish navbati so'ragan foydalanuvchida
 * @param counterpartPhotoId rasm qo'yilmagan bo'lsa, {@code null}
 */
public record OfferView(
        UUID id,
        UUID tripId,
        UUID rideRequestId,
        OfferStatus status,
        boolean iAmDriver,
        boolean proposedByMe,
        String counterpartName,
        UUID counterpartPhotoId,
        long pricePerPerson,
        int partySize,
        GeoPoint pickup,
        GeoPoint dropoff,
        Instant pickupAt,
        Instant expiresAt) {

    static OfferView of(
            Offer offer, UUID viewerId, UserSummary counterpart, Journey journey, Instant now) {
        OfferSubject subject = offer.subject();
        return new OfferView(
                offer.id(),
                subject.tripId(),
                subject.rideRequestId(),
                offer.statusAt(now),
                subject.driverId().equals(viewerId),
                offer.isProposedBy(viewerId),
                counterpart.name(),
                counterpart.photoId(),
                offer.pricePerPerson(),
                subject.partySize(),
                journey.pickup(),
                journey.dropoff(),
                subject.pickupAt(),
                offer.expiresAt());
    }
}
