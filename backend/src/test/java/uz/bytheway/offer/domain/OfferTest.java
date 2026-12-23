package uz.bytheway.offer.domain;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

import java.time.Duration;
import java.time.Instant;
import java.util.UUID;
import org.assertj.core.api.ThrowableAssert.ThrowingCallable;
import org.junit.jupiter.api.Test;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.RouteSegment;

class OfferTest {

    private static final Instant NOW = Instant.parse("2026-12-23T05:00:00Z");
    private static final Instant EXPIRY = NOW.plus(Duration.ofMinutes(5));
    private static final UUID DRIVER = UUID.randomUUID();
    private static final UUID PASSENGER = UUID.randomUUID();

    private final Offer offer = Offer.propose(subject(), DRIVER, 15_000, EXPIRY, NOW);

    @Test
    void recipientAccepts() {
        offer.accept(PASSENGER, NOW);

        assertThat(offer.status()).isEqualTo(OfferStatus.ACCEPTED);
    }

    @Test
    void proposerCannotAnswerOwnOffer() {
        assertFails(() -> offer.accept(DRIVER, NOW), "OFFER_NOT_YOUR_TURN");
        assertFails(() -> offer.reject(DRIVER, NOW), "OFFER_NOT_YOUR_TURN");
        assertFails(() -> offer.counter(DRIVER, 1, EXPIRY, NOW), "OFFER_NOT_YOUR_TURN");
    }

    @Test
    void strangerDoesNotLearnThatOfferExists() {
        assertFails(() -> offer.accept(UUID.randomUUID(), NOW), "OFFER_NOT_FOUND");
    }

    @Test
    void rejectsExpiredOffer() {
        assertFails(() -> offer.accept(PASSENGER, EXPIRY), "OFFER_EXPIRED");
        assertThat(offer.statusAt(EXPIRY)).isEqualTo(OfferStatus.EXPIRED);
    }

    @Test
    void counterReplacesOfferAndPassesTheTurn() {
        Offer counter = offer.counter(PASSENGER, 12_000, EXPIRY, NOW);

        assertThat(offer.status()).isEqualTo(OfferStatus.COUNTERED);
        assertThat(offer.pricePerPerson()).isEqualTo(15_000);
        assertThat(counter.pricePerPerson()).isEqualTo(12_000);
        assertFails(() -> counter.accept(PASSENGER, NOW), "OFFER_NOT_YOUR_TURN");
        counter.accept(DRIVER, NOW);
        assertThat(counter.status()).isEqualTo(OfferStatus.ACCEPTED);
    }

    @Test
    void closedOfferCannotBeAnswered() {
        offer.reject(PASSENGER, NOW);

        assertFails(() -> offer.accept(PASSENGER, NOW), "OFFER_CLOSED");
    }

    @Test
    void onlyProposerWithdraws() {
        assertFails(() -> offer.withdraw(PASSENGER, NOW), "OFFER_NOT_YOUR_TURN");
        offer.withdraw(DRIVER, NOW);
        assertThat(offer.status()).isEqualTo(OfferStatus.CANCELLED);
    }

    private static void assertFails(ThrowingCallable action, String code) {
        assertThatThrownBy(action)
                .isInstanceOfSatisfying(
                        BusinessException.class, error -> assertThat(error.code()).isEqualTo(code));
    }

    private static OfferSubject subject() {
        return new OfferSubject(
                UUID.randomUUID(),
                UUID.randomUUID(),
                DRIVER,
                PASSENGER,
                1,
                new RouteSegment(0.2, 0.7),
                NOW.plus(Duration.ofHours(1)));
    }
}
