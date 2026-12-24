package uz.bytheway.trip.application;

import java.util.Optional;
import uz.bytheway.shared.GeoPoint;

/** Xaritadagi nuqtani odam taniydigan nom bilan ataydigan tashqi servis. */
public interface PlaceNames {

    /** Yaqin atrofda nomli ko'cha bo'lmasa yoki servis ishlamasa, bo'sh. */
    Optional<String> nearestStreet(GeoPoint point);
}
