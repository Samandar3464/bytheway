package uz.bytheway.trip.domain;

import java.time.Instant;

/** Haydovchi e'londa o'zi belgilaydigan shartlar. */
public record TripTerms(Instant departAt, int seats, int radiusMeters, long pricePerPerson) {}
