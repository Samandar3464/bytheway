package uz.bytheway.trip.application;

import uz.bytheway.shared.BusinessException;

final class TripErrors {

    private TripErrors() {}

    static BusinessException notFound() {
        return new BusinessException(
                BusinessException.Kind.NOT_FOUND, "TRIP_NOT_FOUND", "Safar topilmadi");
    }
}
