package uz.bytheway.notification.application;

/** Ilovaga nima o'zgarganini aytadi. Ma'lumotning o'zini ilova odatdagi API'dan oladi. */
public enum Signal {
    OFFER_RECEIVED(true),
    OFFER_ACCEPTED(true),
    OFFER_CLOSED(false),
    BOOKING_CANCELLED(true),
    BOOKING_UPDATED(false),
    DRIVER_DEPARTED(true),
    PASSENGER_FOUND(true),
    MATCH_FOUND(true),
    DRIVER_REVIEWED(false),
    DRIVER_REVOKED(true),
    TRIP_CANCELLED(true),
    RIDE_REQUEST_CANCELLED(true),
    RIDE_REQUEST_EXPIRING(true);

    private final boolean pushed;

    Signal(boolean pushed) {
        this.pushed = pushed;
    }

    /** Yopiq ilovaga faqat foydalanuvchi bilishi kerak bo'lgan o'zgarish boradi. */
    boolean isPushed() {
        return pushed;
    }
}
