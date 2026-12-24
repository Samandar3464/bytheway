package uz.bytheway.trip;

import java.util.UUID;

/** Haydovchining o'zi emas, administrator bekor qildi, shuning uchun haydovchiga ham aytiladi. */
public record TripCancelledByAdmin(UUID tripId, UUID driverId) {}
