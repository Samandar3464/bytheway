package uz.bytheway.tracking.application;

import java.time.Instant;

/**
 * Haydovchi yo'lovchiga qancha yaqinlashgani. Xaritada chizilmaydi, matn bilan ko'rsatiladi.
 *
 * @param state yo'lga chiqmagan bo'lsa qolgan maydonlar bo'sh
 * @param updatedAt haydovchining oxirgi xabari, eskirgan bo'lsa ilova buni aytadi
 */
public record ApproachView(
        State state, Integer distanceMeters, Integer minutes, Instant updatedAt) {

    static final ApproachView NOT_STARTED = new ApproachView(State.NOT_STARTED, null, null, null);

    public enum State {
        NOT_STARTED,
        ON_THE_WAY,
        ARRIVED
    }
}
