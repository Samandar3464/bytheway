package uz.bytheway.shared;

import org.springframework.data.jpa.domain.Specification;

/** Administrator ro'yxatlaridagi tanlanmasligi ham mumkin bo'lgan filtr. */
public final class OptionalFilter {

    private OptionalFilter() {}

    /** Qiymat berilmagan bo'lsa, hech narsani cheklamaydi. */
    public static <T> Specification<T> equal(String attribute, Object value) {
        return value == null
                ? Specification.unrestricted()
                : (row, query, builder) -> builder.equal(row.get(attribute), value);
    }
}
