package uz.bytheway.notification.application;

import java.util.UUID;

/** Ilovasi ochiq foydalanuvchiga signal yetkazadi, ochiq bo'lmasa hech narsa qilmaydi. */
public interface LiveChannel {

    void send(UUID userId, Signal signal);
}
