package uz.bytheway.trip;

import uz.bytheway.shared.GeoPoint;

/** Yo'lovchining chiqish va tushish nuqtasi. */
public record Leg(GeoPoint pickup, GeoPoint dropoff) {}
