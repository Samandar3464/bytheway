package uz.bytheway.trip.application;

import java.util.List;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.Leg;
import uz.bytheway.trip.domain.PlannedRoute;

/** Yo'l bo'yicha marshrut hisoblaydigan tashqi servis. Tirbandlikni hisobga olmaydi. */
public interface RoutePlanner {

    PlannedRoute plan(GeoPoint start, GeoPoint end);

    /**
     * Har yo'lovchini olib, tushirib o'tgandagi umumiy masofa, metrda, {@code legs} tartibida.
     * Servis ishlamasa, bo'sh qaytadi. Yo'l topilmagan yo'lovchi o'rnida {@code null} turadi.
     */
    List<Integer> distancesThrough(GeoPoint start, GeoPoint end, List<Leg> legs);
}
