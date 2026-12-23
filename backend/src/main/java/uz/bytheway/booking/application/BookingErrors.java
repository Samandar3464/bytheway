package uz.bytheway.booking.application;

import uz.bytheway.shared.BusinessException;

final class BookingErrors {

    private BookingErrors() {}

    static BusinessException tripNotStarted() {
        return conflict("TRIP_NOT_STARTED", "Avval safarni boshlang");
    }

    static BusinessException passengersLeft() {
        return conflict("PASSENGERS_LEFT", "Hamma yo'lovchi tushgani yoki kelmaganini belgilang");
    }

    static BusinessException passengerOnBoard() {
        return conflict(
                "PASSENGER_ON_BOARD", "Mashinada yo'lovchi bor, safarni bekor qilib bo'lmaydi");
    }

    static BusinessException notAwaiting() {
        return conflict("BOOKING_STATUS_CHANGED", "Kelishuv holati o'zgargan");
    }

    static BusinessException notCompleted() {
        return conflict("BOOKING_NOT_COMPLETED", "Safar tugagach baholash mumkin");
    }

    private static BusinessException conflict(String code, String message) {
        return new BusinessException(BusinessException.Kind.CONFLICT, code, message);
    }

    static BusinessException notFound() {
        return new BusinessException(
                BusinessException.Kind.NOT_FOUND, "BOOKING_NOT_FOUND", "Kelishuv topilmadi");
    }
}
