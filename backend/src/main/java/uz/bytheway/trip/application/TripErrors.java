package uz.bytheway.trip.application;

import uz.bytheway.shared.BusinessException;

final class TripErrors {

    private TripErrors() {}

    static BusinessException notStarted() {
        return new BusinessException(
                BusinessException.Kind.CONFLICT, "TRIP_NOT_STARTED", "Safar yo'lda emas");
    }

    static BusinessException anotherActive() {
        return new BusinessException(
                BusinessException.Kind.CONFLICT,
                "ANOTHER_TRIP_ACTIVE",
                "Avval yo'ldagi safaringizni yakunlang");
    }

    static BusinessException savedRouteNotFound() {
        return new BusinessException(
                BusinessException.Kind.NOT_FOUND, "SAVED_ROUTE_NOT_FOUND", "Shablon topilmadi");
    }

    static BusinessException notFound() {
        return new BusinessException(
                BusinessException.Kind.NOT_FOUND, "TRIP_NOT_FOUND", "Safar topilmadi");
    }
}
