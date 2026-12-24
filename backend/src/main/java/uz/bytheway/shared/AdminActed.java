package uz.bytheway.shared;

import java.util.UUID;

/**
 * Administrator biror amal bajardi. Amal bilan bir tranzaksiyada e'lon qilinadi: jurnalga tushmagan
 * amal bajarilmaydi. {@code shared} da turadi, chunki uni deyarli har modul e'lon qiladi.
 *
 * @param targetId amal qaysi yozuv ustida bajarilgani, sozlamada {@code null}
 * @param personId amal kimga tegishli, ikki tomonga birdek tegishli bo'lsa, {@code null}
 * @param reason sababi so'ralmaydigan amalda {@code null}
 * @param change sozlamaning nomi, eski va yangi qiymati, boshqa amalda {@code null}
 */
public record AdminActed(
        UUID adminId,
        AdminAction action,
        UUID targetId,
        UUID personId,
        String reason,
        String change) {

    public AdminActed(
            UUID adminId, AdminAction action, UUID targetId, UUID personId, String reason) {
        this(adminId, action, targetId, personId, reason, null);
    }
}
