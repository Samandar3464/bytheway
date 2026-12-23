package uz.bytheway.offer.domain;

public enum Side {
    DRIVER,
    PASSENGER;

    Side opposite() {
        return this == DRIVER ? PASSENGER : DRIVER;
    }
}
