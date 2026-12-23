package uz.bytheway.identity.application;

import java.security.SecureRandom;
import java.util.UUID;

/** Kod qisqa, shuning uchun xeshga urinish ID'si qo'shiladi: bir xil kodlar xeshi har xil. */
final class LoginCodes {

    private static final int COMBINATIONS = 1_000_000;
    private static final SecureRandom RANDOM = new SecureRandom();

    private LoginCodes() {}

    static String next() {
        return "%06d".formatted(RANDOM.nextInt(COMBINATIONS));
    }

    static String hash(UUID requestId, String code) {
        return TokenHasher.sha256(requestId + ":" + code);
    }
}
