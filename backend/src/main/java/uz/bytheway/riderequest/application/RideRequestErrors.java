package uz.bytheway.riderequest.application;

import uz.bytheway.shared.BusinessException;

final class RideRequestErrors {

    private RideRequestErrors() {}

    static BusinessException savedRequestNotFound() {
        return new BusinessException(
                BusinessException.Kind.NOT_FOUND, "SAVED_REQUEST_NOT_FOUND", "Shablon topilmadi");
    }

    static BusinessException notFound() {
        return new BusinessException(
                BusinessException.Kind.NOT_FOUND, "RIDE_REQUEST_NOT_FOUND", "E'lon topilmadi");
    }
}
