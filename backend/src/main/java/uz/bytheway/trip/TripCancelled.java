package uz.bytheway.trip;

import java.util.UUID;

/**
 * Shu tranzaksiyada takliflar va kelishuvlar ham yopiladi.
 *
 * @param driverBlocked mashinada yo'lovchi bo'lsa ham safar yopiladi
 */
public record TripCancelled(UUID tripId, boolean driverBlocked) {}
