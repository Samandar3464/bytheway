package uz.bytheway.identity.application;

import java.time.Instant;
import java.util.UUID;

/**
 * @param codeSent kod botga yuborildi. Aks holda odam avval {@code botUrl} ni ochib, raqamini
 *     tasdiqlaydi
 */
public record StartedLogin(UUID id, String botUrl, boolean codeSent, Instant expiresAt) {}
