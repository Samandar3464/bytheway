package uz.bytheway.notification.application;

import java.util.List;
import java.util.UUID;

/** Push oladigan telefonlar. Bitta telefon bir vaqtda faqat bitta foydalanuvchiniki. */
public interface PushDevices {

    void assign(String installationId, UUID userId);

    List<String> findByUser(UUID userId);

    void remove(String installationId);

    void removeAll(UUID userId);
}
