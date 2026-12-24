package uz.bytheway.matching.application;

import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.DriverPlace;

/**
 * @param pickup so'ragan yo'lovchining o'z chiqish joyi
 */
public record MatchedDriverPlace(DriverPlace driver, GeoPoint pickup) {}
