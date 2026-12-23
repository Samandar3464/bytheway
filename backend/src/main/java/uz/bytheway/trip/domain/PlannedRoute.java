package uz.bytheway.trip.domain;

import java.time.Duration;
import org.locationtech.jts.geom.LineString;

/** Yo'l bo'yicha hisoblangan marshrut. */
public record PlannedRoute(LineString path, int distanceMeters, Duration duration) {}
