package uz.bytheway.booking;

import java.util.UUID;

/** Kelishuv haydovchi tomonidan bekor bo'ldi, yo'lovchi yana mashina qidiradi. */
public record PassengerReleased(UUID rideRequestId, UUID driverId) {}
