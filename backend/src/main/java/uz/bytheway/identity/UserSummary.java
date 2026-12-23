package uz.bytheway.identity;

import java.util.UUID;

/**
 * @param photoId rasm qo'yilmagan bo'lsa, {@code null}
 */
public record UserSummary(UUID id, String name, String phone, UUID photoId) {}
