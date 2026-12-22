package uz.bytheway.identity.domain;

/** Telegram tasdiqlagan hisob. {@code phone} doim "+998901234567" ko'rinishida. */
public record TelegramAccount(String subject, String phone, String name, String photoUrl) {}
