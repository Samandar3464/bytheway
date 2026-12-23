package uz.bytheway.trip.domain;

import java.util.Set;

public enum TripStatus {
    PLANNED,
    ACTIVE,
    COMPLETED,
    CANCELLED;

    boolean canBecome(TripStatus next) {
        Set<TripStatus> allowed =
                switch (this) {
                    case PLANNED -> Set.of(ACTIVE, CANCELLED);
                    case ACTIVE -> Set.of(COMPLETED, CANCELLED);
                    case COMPLETED, CANCELLED -> Set.of();
                };
        return allowed.contains(next);
    }
}
