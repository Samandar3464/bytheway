package uz.bytheway.booking.application;

import uz.bytheway.shared.BusinessException;

final class BookingErrors {

    private BookingErrors() {}

    static BusinessException notFound() {
        return new BusinessException(
                BusinessException.Kind.NOT_FOUND, "BOOKING_NOT_FOUND", "Kelishuv topilmadi");
    }
}
