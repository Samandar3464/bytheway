package uz.bytheway.identity.application;

import java.time.Instant;

/** Telegram ID token'i ikkinchi marta ishlatilishining oldini oladi. */
public interface UsedLoginTokens {

    /** Token birinchi marta kelgan bo'lsa {@code true}. */
    boolean markUsed(String tokenHash, Instant now);

    void deleteUsedBefore(Instant threshold);
}
