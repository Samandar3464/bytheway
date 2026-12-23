package uz.bytheway.notification.application;

/** Yopiq ilovaga xabar yetkazadigan tashqi servis. Xatosi asosiy oqimga chiqmaydi. */
public interface PushGateway {

    Result send(String installationId, PushMessage message);

    enum Result {
        SENT,
        FAILED,
        /** Ilova o'chirilgan yoki hisobdan chiqilgan, bu qurilmaga boshqa yuborilmaydi. */
        UNREGISTERED
    }
}
