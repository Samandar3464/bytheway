package uz.bytheway.trip;

import java.util.UUID;

/** Shu tranzaksiyada takliflar va kelishuvlar ham yopiladi. */
public record TripCancelled(UUID tripId) {}
