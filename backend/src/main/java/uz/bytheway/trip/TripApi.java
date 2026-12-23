package uz.bytheway.trip;

import java.util.List;

/** Boshqa modullar safarlarga faqat shu interfeys orqali murojaat qiladi. */
public interface TripApi {

    /** Yo'lovchining ikki nuqtasidan shu tartibda va shu vaqtda o'tadigan safarlar. */
    List<TripCandidate> findPassingBy(PassengerRoute passenger, int limit);
}
