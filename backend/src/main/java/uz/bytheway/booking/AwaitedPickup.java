package uz.bytheway.booking;

import java.util.UUID;

/**
 * Haydovchini kutayotgan yo'lovchi.
 *
 * @param routePosition chiqish joyining marshrutdagi o'rni
 */
public record AwaitedPickup(UUID tripId, double routePosition) {}
