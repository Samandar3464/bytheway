package uz.bytheway.identity.domain;

/** Bot orqali tasdiqlangan hisob. {@code phone} doim "+998901234567" ko'rinishida. */
public record TelegramAccount(String subject, String phone, String name) {}
