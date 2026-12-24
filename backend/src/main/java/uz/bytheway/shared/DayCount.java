package uz.bytheway.shared;

import java.time.LocalDate;

/** Bazadagi kunlik sanoq qatori, yozuvsiz kun unda bo'lmaydi. */
public interface DayCount {

    LocalDate getDay();

    long getTotal();
}
