package uz.bytheway.riderequest.domain;

import java.util.Set;

public enum RideRequestStatus {
    OPEN,
    MATCHED,
    EXPIRED,
    CANCELLED;

    boolean canBecome(RideRequestStatus next) {
        Set<RideRequestStatus> allowed =
                switch (this) {
                    case OPEN -> Set.of(MATCHED, EXPIRED, CANCELLED);
                    case MATCHED, EXPIRED, CANCELLED -> Set.of();
                };
        return allowed.contains(next);
    }
}
