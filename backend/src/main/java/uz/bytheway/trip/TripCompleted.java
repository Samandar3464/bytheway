package uz.bytheway.trip;

import java.util.UUID;

/** Shu tranzaksiyada tarqaladi: yakunlashga qarshi modul xato berib, uni to'xtata oladi. */
public record TripCompleted(UUID tripId) {}
