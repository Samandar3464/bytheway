package uz.bytheway.identity.application;

/** Yuklangan rasmni boshqalarga ko'rsatsa bo'ladigan holga keltiradi. */
public interface PhotoEditor {

    /** Kichik kvadrat JPEG. Suratga olingan joy kabi yashirin ma'lumot unda qolmaydi. */
    byte[] toProfilePhoto(byte[] original);
}
