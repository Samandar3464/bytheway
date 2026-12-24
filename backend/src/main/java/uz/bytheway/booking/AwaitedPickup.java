package uz.bytheway.booking;

import java.util.UUID;
import uz.bytheway.shared.GeoPoint;

/**
 * Haydovchini kutayotgan yo'lovchi.
 *
 * @param location yo'lovchi kutayotgan joy, marshrutdan chetda bo'lishi mumkin
 * @param routePosition chiqish joyining marshrutdagi o'rni
 */
public record AwaitedPickup(UUID tripId, GeoPoint location, double routePosition) {}
