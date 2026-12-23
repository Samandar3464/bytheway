package uz.bytheway.identity.application;

import java.util.Locale;

/** Botga yozgan odam. {@code id} uning Telegram ID'si. */
public record BotUser(String id, String name, Locale language) {}
