package uz.bytheway.trip;

import java.util.UUID;

/** Tranzaksiya oxirigacha qulflangan ochiq safar. */
public record LockedTrip(UUID id, UUID driverId, int seats, boolean onTheWay) {}
