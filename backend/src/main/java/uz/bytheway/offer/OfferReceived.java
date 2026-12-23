package uz.bytheway.offer;

import java.util.UUID;

/** Yangi taklif yoki qarshi narx keldi, javob berish navbati {@code recipientId} da. */
public record OfferReceived(UUID offerId, UUID recipientId) {}
