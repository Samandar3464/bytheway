package uz.bytheway.trip.application;

import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.domain.PlannedRoute;

/** Yo'l bo'yicha marshrut hisoblaydigan tashqi servis. Tirbandlikni hisobga olmaydi. */
public interface RoutePlanner {

    PlannedRoute plan(GeoPoint start, GeoPoint end);
}
