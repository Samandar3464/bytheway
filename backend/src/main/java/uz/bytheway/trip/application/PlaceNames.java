package uz.bytheway.trip.application;

import java.util.Optional;
import uz.bytheway.shared.GeoPoint;

/** Xaritadagi nuqtani odam taniydigan nom bilan ataydigan tashqi servis. */
public interface PlaceNames {

    /**
     * Yaqin atrofda nomli ko'cha bo'lmasa, bo'sh.
     *
     * @throws Unavailable servis javob bermadi, ko'cha bor-yo'qligi noma'lum
     */
    Optional<String> nearestStreet(GeoPoint point);

    class Unavailable extends RuntimeException {
        public Unavailable(Throwable cause) {
            super(cause);
        }
    }
}
