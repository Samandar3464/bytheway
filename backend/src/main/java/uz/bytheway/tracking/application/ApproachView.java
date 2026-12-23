package uz.bytheway.tracking.application;

import java.time.Instant;
import uz.bytheway.shared.GeoPoint;

/**
 * Haydovchi yo'lovchiga qancha yaqinlashgani. Faqat uni kutayotgan yo'lovchiga beriladi.
 *
 * @param state yo'lga chiqmagan bo'lsa qolgan maydonlar bo'sh
 * @param location OpenStreetMap xaritasida ko'rsatiladi, Yandex xaritasida mashina chizilmaydi
 * @param updatedAt haydovchining oxirgi xabari, eskirgan bo'lsa ilova buni aytadi
 */
public record ApproachView(
        State state,
        Integer distanceMeters,
        Integer minutes,
        GeoPoint location,
        Instant updatedAt) {

    static final ApproachView NOT_STARTED =
            new ApproachView(State.NOT_STARTED, null, null, null, null);

    public enum State {
        NOT_STARTED,
        ON_THE_WAY,
        ARRIVED
    }
}
