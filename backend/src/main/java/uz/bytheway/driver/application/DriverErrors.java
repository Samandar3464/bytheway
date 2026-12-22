package uz.bytheway.driver.application;

import uz.bytheway.shared.BusinessException;

final class DriverErrors {

    private DriverErrors() {}

    static BusinessException verificationNotFound() {
        return new BusinessException(
                BusinessException.Kind.NOT_FOUND, "VERIFICATION_NOT_FOUND", "Ariza topilmadi");
    }
}
