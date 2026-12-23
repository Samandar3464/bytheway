package uz.bytheway.shared;

/**
 * Yo'lovchi mashinada bo'ladigan marshrut bo'lagi. Qiymatlar marshrut uzunligining ulushi: 0
 * boshlanish, 1 tugash. Tushgan joyidan boshqa yo'lovchi chiqa oladi, shuning uchun {@code end}
 * bo'lakka kirmaydi.
 */
public record RouteSegment(double start, double end) {

    public RouteSegment {
        if (start < 0 || end > 1 || start >= end) {
            throw new IllegalArgumentException("Marshrut bo'lagi noto'g'ri");
        }
    }

    public boolean contains(double position) {
        return start <= position && position < end;
    }

    public boolean overlaps(RouteSegment other) {
        return start < other.end && other.start < end;
    }
}
