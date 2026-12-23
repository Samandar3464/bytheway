package uz.bytheway.identity;

/** Boshqa modullar administratorlarga shu interfeys orqali xabar beradi. */
public interface AdminMessenger {

    /**
     * Hamma administratorga Telegram boti orqali, har biriga o'z tilida yozadi. Fonda ishlaydi,
     * so'rov kutib turmaydi.
     *
     * @param messageKey matn kaliti {@code messages.properties} da
     */
    void send(String messageKey, Object... arguments);
}
