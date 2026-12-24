package uz.bytheway.identity.domain;

public enum Role {
    USER,
    /** Paneldan tayinlanadi: ariza, shikoyat, bloklash va bekor qilish bilan ishlaydi. */
    MODERATOR,
    /** Bosh administrator. Faqat telefoni {@code ADMIN_PHONES} da turgan odam. */
    ADMIN
}
