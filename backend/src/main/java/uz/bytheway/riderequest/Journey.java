package uz.bytheway.riderequest;

import uz.bytheway.shared.GeoPoint;

public record Journey(GeoPoint pickup, GeoPoint dropoff) {}
