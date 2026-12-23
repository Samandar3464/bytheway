package uz.bytheway.booking;

import java.util.UUID;

/**
 * @param counterpartId kelishuvni bekor qilmagan tomon
 */
public record BookingCancelled(UUID bookingId, UUID counterpartId) {}
