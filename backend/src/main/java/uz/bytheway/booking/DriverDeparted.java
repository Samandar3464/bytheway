package uz.bytheway.booking;

import java.util.UUID;

/** Kelishilgan safarning haydovchisi yo'lga chiqdi. */
public record DriverDeparted(UUID bookingId, UUID passengerId) {}
