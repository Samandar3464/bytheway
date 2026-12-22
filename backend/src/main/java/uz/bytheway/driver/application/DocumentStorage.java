package uz.bytheway.driver.application;

/** Hujjat rasmlari uchun yopiq ombor. */
public interface DocumentStorage {

    /** Faylni saqlab, uning kalitini qaytaradi. */
    String store(byte[] content);

    byte[] load(String key);

    void delete(String key);
}
