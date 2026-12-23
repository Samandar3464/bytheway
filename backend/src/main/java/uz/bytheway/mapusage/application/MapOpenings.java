package uz.bytheway.mapusage.application;

import java.time.LocalDate;
import java.util.UUID;

/** Kun davomida xarita ochgan odamlar. */
public interface MapOpenings {

    /** Odam bugun birinchi marta ochgan bo'lsa {@code true}. */
    boolean add(LocalDate day, UUID userId);

    int countUsers(LocalDate day);

    /** Shu kun uchun birinchi ogohlantirish bo'lsa {@code true}. */
    boolean markAlerted(LocalDate day);

    void deleteBefore(LocalDate day);
}
