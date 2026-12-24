package uz.bytheway.shared;

/** Administrator bajaradigan va jurnalga yoziladigan amallar. */
public enum AdminAction {
    DRIVER_APPROVED,
    DRIVER_REJECTED,
    DRIVER_REVOKED,
    USER_BLOCKED,
    USER_UNBLOCKED,
    PHOTO_REMOVED,
    COMPLAINT_RESOLVED,
    TRIP_CANCELLED,
    RIDE_REQUEST_CANCELLED,
    BOOKING_CANCELLED,
    MODERATOR_APPOINTED,
    MODERATOR_DISMISSED,
    SETTING_CHANGED
}
