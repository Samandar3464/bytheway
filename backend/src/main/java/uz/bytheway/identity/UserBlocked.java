package uz.bytheway.identity;

import java.util.UUID;

/** Shu tranzaksiyada foydalanuvchining ochiq safarlari, e'lonlari va kelishuvlari yopiladi. */
public record UserBlocked(UUID userId) {}
