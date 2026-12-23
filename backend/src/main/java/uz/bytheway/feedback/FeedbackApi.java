package uz.bytheway.feedback;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;

/** Boshqa modullar bahoni faqat shu interfeys orqali o'qiydi. */
public interface FeedbackApi {

    /** Hali baholanmagan foydalanuvchi natijada bo'lmaydi. */
    Map<UUID, RatingSummary> findRatings(Collection<UUID> userIds);
}
