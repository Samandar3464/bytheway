package uz.bytheway.identity.infrastructure;

/** Bot kaliti so'rov manzilida turadi, shuning uchun asl xato zanjirga qo'shilmaydi. */
class TelegramApiException extends RuntimeException {

    TelegramApiException(String method, String reason) {
        super("Telegram " + method + ": " + reason);
    }
}
