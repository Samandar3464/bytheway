package uz.bytheway.offer.application;

import uz.bytheway.shared.BusinessException;

final class OfferErrors {

    private OfferErrors() {}

    static BusinessException notFound() {
        return new BusinessException(
                BusinessException.Kind.NOT_FOUND, "OFFER_NOT_FOUND", "Taklif topilmadi");
    }

    static BusinessException notParticipant() {
        return new BusinessException(
                BusinessException.Kind.FORBIDDEN,
                "OFFER_NOT_ALLOWED",
                "Taklifni faqat safar yoki e'lon egasi yuboradi");
    }

    static BusinessException alreadyPending() {
        return conflict("OFFER_ALREADY_PENDING", "Bu e'lon bo'yicha javob kutayotgan taklif bor");
    }

    static BusinessException routeMismatch() {
        return conflict("ROUTE_MISMATCH", "Safar va e'lon yo'nalishi yoki vaqti mos emas");
    }

    static BusinessException noFreeSeats() {
        return conflict("NO_FREE_SEATS", "Bu yo'lda bo'sh o'rin qolmagan");
    }

    private static BusinessException conflict(String code, String message) {
        return new BusinessException(BusinessException.Kind.CONFLICT, code, message);
    }
}
