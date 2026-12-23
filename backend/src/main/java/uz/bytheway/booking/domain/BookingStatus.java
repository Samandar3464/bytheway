package uz.bytheway.booking.domain;

import java.util.Set;

public enum BookingStatus {
    ACCEPTED,
    PICKED_UP,
    COMPLETED,
    CANCELLED,
    NO_SHOW;

    /** Shu holatlarda yo'lovchi mashinada o'rin egallaydi. */
    public static final Set<BookingStatus> HOLDING_SEAT = Set.of(ACCEPTED, PICKED_UP);

    boolean canBecome(BookingStatus next) {
        Set<BookingStatus> allowed =
                switch (this) {
                    case ACCEPTED -> Set.of(PICKED_UP, CANCELLED, NO_SHOW);
                    case PICKED_UP -> Set.of(COMPLETED);
                    case COMPLETED, CANCELLED, NO_SHOW -> Set.of();
                };
        return allowed.contains(next);
    }
}
