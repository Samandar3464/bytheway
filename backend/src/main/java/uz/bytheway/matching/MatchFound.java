package uz.bytheway.matching;

import java.util.UUID;

/** Yo'lovchining ochiq e'loniga mos yangi safar chiqdi. */
public record MatchFound(UUID passengerId, UUID rideRequestId) {}
