package uz.bytheway.booking;

import java.util.UUID;

/** Haydovchi yo'lovchini chiqqan, tushgan yoki kelmagan deb belgiladi. */
public record BookingProgressed(UUID bookingId, UUID passengerId) {}
