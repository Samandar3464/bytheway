package uz.bytheway.offer.domain;

public enum OfferStatus {
    PENDING,
    ACCEPTED,
    REJECTED,
    COUNTERED,
    EXPIRED,
    CANCELLED;

    /** Javob kutayotgan taklifdan boshqa hamma holat yakuniy. */
    boolean canBecome(OfferStatus next) {
        return this == PENDING && next != PENDING;
    }
}
