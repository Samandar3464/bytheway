package uz.bytheway.identity.application;

import uz.bytheway.identity.domain.TelegramAccount;

/** Telegram ID token'ini tekshiradi. Yaroqsiz bo'lsa, BusinessException tashlaydi. */
public interface TelegramTokenVerifier {

    TelegramAccount verify(String idToken);
}
