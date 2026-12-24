package uz.bytheway.trip;

import java.util.List;
import java.util.Optional;
import java.util.UUID;
import uz.bytheway.shared.GeoPoint;

/** Boshqa modullar safarlarga faqat shu interfeys orqali murojaat qiladi. */
public interface TripApi {

    /** Yo'lovchining ikki nuqtasidan shu tartibda va shu vaqtda o'tadigan safarlar. */
    List<TripCandidate> findPassingBy(PassengerRoute passenger, int limit);

    /** Shu safar yo'lovchiga mos bo'lsa, uning marshrutdagi o'rni. */
    Optional<TripCandidate> findPassingBy(UUID tripId, PassengerRoute passenger);

    /** Faqat egasiga va faqat ochiq safarni beradi. */
    TripRoute requireOpenRoute(UUID tripId, UUID driverId);

    /**
     * Yo'lovchilar uchun qo'shimcha yo'l, metrda, {@code legs} tartibida. Hisoblab bo'lmasa,
     * o'rnida {@code null} turadi.
     */
    List<Integer> extraDistances(TripRoute trip, List<Leg> legs);

    void reportLocation(UUID tripId, UUID driverId, GeoPoint location);

    /** Safar yo'lda bo'lmasa, bo'sh. */
    Optional<TripProgress> findProgress(UUID tripId);

    /** Faqat ochiq safar uchun. Kim ko'rishi mumkinligini chaqiruvchi tekshiradi. */
    DriverPlace requireDriverPlace(UUID tripId);

    /** Chaqiruvchining tranzaksiyasida qulflaydi. Yo'lovchi e'lonidan oldin chaqiriladi. */
    LockedTrip lockOpen(UUID tripId);
}
