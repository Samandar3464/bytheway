package uz.bytheway.trip;

import java.util.UUID;

/**
 * Tranzaksiya oxirigacha qulflangan ochiq safar.
 *
 * @param passedPosition marshrutning o'tilgan ulushi, yo'lga chiqmagan bo'lsa 0
 */
public record LockedTrip(
        UUID id, UUID driverId, int seats, boolean onTheWay, double passedPosition) {

    public boolean hasPassed(double position) {
        return passedPosition > position;
    }
}
