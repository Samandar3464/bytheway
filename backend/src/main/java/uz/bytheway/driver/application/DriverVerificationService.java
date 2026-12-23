package uz.bytheway.driver.application;

import java.time.Clock;
import java.time.Instant;
import java.util.Optional;
import java.util.UUID;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;
import uz.bytheway.driver.domain.DocumentKeys;
import uz.bytheway.driver.domain.DriverProfile;
import uz.bytheway.driver.domain.DriverProfileRepository;
import uz.bytheway.driver.domain.VehicleDetails;
import uz.bytheway.shared.BusinessException;
import uz.bytheway.shared.ImageFormat;

/** Haydovchining o'z arizasi ustidagi amallari. */
@Service
public class DriverVerificationService {

    private static final Logger log = LoggerFactory.getLogger(DriverVerificationService.class);

    private final DriverProfileRepository profiles;
    private final DocumentStorage storage;
    private final TransactionTemplate transaction;
    private final Clock clock;

    DriverVerificationService(
            DriverProfileRepository profiles,
            DocumentStorage storage,
            TransactionTemplate transaction,
            Clock clock) {
        this.profiles = profiles;
        this.storage = storage;
        this.transaction = transaction;
        this.clock = clock;
    }

    /**
     * Fayl ombori tranzaksiyaga kirmaydi. Shuning uchun yangi fayllar avval yoziladi, baza xato
     * bersa o'chiriladi, eskilari esa faqat baza o'zgargandan keyin o'chiriladi.
     */
    public VerificationView submit(
            UUID userId, VehicleDetails vehicle, byte[] license, byte[] registration) {
        requireImage(license);
        requireImage(registration);
        profiles.findByUserId(userId).ifPresent(DriverProfile::requireCanResubmit);

        DocumentKeys stored = storeDocuments(license, registration);
        Submission submission;
        try {
            submission = transaction.execute(status -> save(userId, vehicle, stored));
        } catch (RuntimeException exception) {
            deleteQuietly(stored);
            throw exception;
        }
        submission.replaced().ifPresent(this::deleteQuietly);
        return submission.view();
    }

    @Transactional(readOnly = true)
    public VerificationView get(UUID userId) {
        return profiles.findByUserId(userId)
                .map(VerificationView::from)
                .orElseThrow(DriverErrors::verificationNotFound);
    }

    private Submission save(UUID userId, VehicleDetails vehicle, DocumentKeys stored) {
        Instant now = clock.instant();
        Optional<DriverProfile> existing = profiles.findByUserId(userId);
        if (existing.isEmpty()) {
            DriverProfile created =
                    profiles.save(DriverProfile.submit(userId, vehicle, stored, now));
            return new Submission(VerificationView.from(created), Optional.empty());
        }
        DriverProfile profile = existing.get();
        DocumentKeys replaced = profile.documents();
        profile.resubmit(vehicle, stored, now);
        return new Submission(VerificationView.from(profile), Optional.of(replaced));
    }

    private DocumentKeys storeDocuments(byte[] license, byte[] registration) {
        String licenseKey = storage.store(license);
        try {
            return new DocumentKeys(licenseKey, storage.store(registration));
        } catch (RuntimeException exception) {
            deleteQuietly(licenseKey);
            throw exception;
        }
    }

    private void deleteQuietly(DocumentKeys keys) {
        deleteQuietly(keys.driverLicense());
        deleteQuietly(keys.vehicleRegistration());
    }

    /** Ortiqcha fayl qolib ketishi foydalanuvchi so'rovini buzmasligi kerak. */
    private void deleteQuietly(String key) {
        try {
            storage.delete(key);
        } catch (RuntimeException exception) {
            log.warn("Hujjat fayli o'chirilmadi: {}", key, exception);
        }
    }

    private static void requireImage(byte[] content) {
        if (ImageFormat.detect(content).isEmpty()) {
            throw new BusinessException(
                    BusinessException.Kind.INVALID,
                    "DOCUMENT_FORMAT_UNSUPPORTED",
                    "Faqat JPEG yoki PNG rasm qabul qilinadi");
        }
    }

    private record Submission(VerificationView view, Optional<DocumentKeys> replaced) {}
}
