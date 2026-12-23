package uz.bytheway.offer;

import java.util.UUID;

/** Taklif kelishuvsiz yopildi: rad etildi, qaytarib olindi yoki imkoni qolmadi. */
public record OfferClosed(UUID offerId, UUID driverId, UUID passengerId) {}
