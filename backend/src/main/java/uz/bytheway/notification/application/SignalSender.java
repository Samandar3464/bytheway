package uz.bytheway.notification.application;

import java.util.UUID;
import org.springframework.stereotype.Component;

/**
 * Signalni ikki yo'l bilan yuboradi. Uzilgan ulanish serverda birozgacha ochiq ko'rinadi, shuning
 * uchun push "ilova yopiq" degan taxminsiz doim ketadi. Ilova ochiq bo'lsa, Android uni
 * ko'rsatmaydi.
 */
@Component
class SignalSender {

    private final LiveChannel liveChannel;
    private final PushService pushes;

    SignalSender(LiveChannel liveChannel, PushService pushes) {
        this.liveChannel = liveChannel;
        this.pushes = pushes;
    }

    void send(UUID userId, Signal signal) {
        liveChannel.send(userId, signal);
        if (signal.isPushed()) {
            pushes.send(userId, signal);
        }
    }
}
