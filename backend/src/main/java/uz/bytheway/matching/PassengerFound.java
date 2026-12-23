package uz.bytheway.matching;

import java.util.UUID;

/** Haydovchining ochiq safari yo'lida yangi yo'lovchi chiqdi. */
public record PassengerFound(UUID driverId, UUID tripId) {}
