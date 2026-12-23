package uz.bytheway.booking;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.List;
import org.junit.jupiter.api.Test;
import uz.bytheway.booking.SeatPlan.Seating;
import uz.bytheway.shared.RouteSegment;

class SeatPlanTest {

    @Test
    void emptyTripHasNoOccupiedSeats() {
        assertThat(new SeatPlan(List.of()).occupiedWithin(new RouteSegment(0, 1))).isZero();
    }

    @Test
    void seatIsFreeAgainWherePassengerGetsOff() {
        SeatPlan plan = plan(seating(0.1, 0.5, 3));

        assertThat(plan.occupiedWithin(new RouteSegment(0.5, 0.9))).isZero();
        assertThat(plan.occupiedWithin(new RouteSegment(0.49, 0.9))).isEqualTo(3);
    }

    @Test
    void countsOnlyPassengersWhoRideTogether() {
        SeatPlan plan = plan(seating(0.0, 0.4, 2), seating(0.4, 0.8, 1), seating(0.6, 0.9, 1));

        assertThat(plan.occupiedWithin(new RouteSegment(0.2, 1))).isEqualTo(2);
        assertThat(plan.occupiedWithin(new RouteSegment(0.4, 0.5))).isEqualTo(1);
        assertThat(plan.occupiedWithin(new RouteSegment(0.5, 0.7))).isEqualTo(2);
    }

    private static SeatPlan plan(Seating... seatings) {
        return new SeatPlan(List.of(seatings));
    }

    private static Seating seating(double start, double end, int seats) {
        return new Seating(new RouteSegment(start, end), seats);
    }
}
