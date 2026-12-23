package uz.bytheway.identity.domain;

import java.time.LocalDate;

/** Odam ro'yxatdan o'tishda o'zi yozadigan ma'lumot. */
public record PersonalDetails(
        String firstName, String lastName, LocalDate birthDate, Language language) {}
