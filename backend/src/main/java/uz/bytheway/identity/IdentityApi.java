package uz.bytheway.identity;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;

/** Boshqa modullar foydalanuvchi ma'lumotini faqat shu interfeys orqali oladi. */
public interface IdentityApi {

    Map<UUID, UserSummary> findUsers(Collection<UUID> ids);
}
