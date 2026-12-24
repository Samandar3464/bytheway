package uz.bytheway.shared.web;

import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;

/** Administrator ro'yxatlarining umumiy tartibi. */
public final class NewestFirst {

    /** Vaqti teng yozuvlar sahifalar orasida takrorlanmasligi uchun ID ham qatnashadi. */
    private static final Sort ORDER = Sort.by(Sort.Order.desc("createdAt"), Sort.Order.asc("id"));

    private NewestFirst() {}

    public static Pageable page(int page, int size) {
        return PageRequest.of(page, size, ORDER);
    }
}
