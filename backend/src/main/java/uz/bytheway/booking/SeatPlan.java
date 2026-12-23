package uz.bytheway.booking;

import java.util.List;
import java.util.stream.DoubleStream;
import uz.bytheway.shared.RouteSegment;

/** Bitta safardagi band o'rinlar. Biri tushgan joydan boshqasi chiqishi mumkin. */
public record SeatPlan(List<Seating> seatings) {

    /** Band o'rinlar faqat kimdir chiqqan joyda ko'payadi, shuning uchun o'sha joylar yetarli. */
    public int occupiedWithin(RouteSegment segment) {
        return DoubleStream.concat(
                        DoubleStream.of(segment.start()),
                        seatings.stream()
                                .mapToDouble(seating -> seating.segment().start())
                                .filter(segment::contains))
                .mapToInt(this::occupiedAt)
                .max()
                .orElse(0);
    }

    private int occupiedAt(double position) {
        return seatings.stream()
                .filter(seating -> seating.segment().contains(position))
                .mapToInt(Seating::seats)
                .sum();
    }

    public record Seating(RouteSegment segment, int seats) {}
}
