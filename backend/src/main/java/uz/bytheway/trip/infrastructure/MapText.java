package uz.bytheway.trip.infrastructure;

import java.util.regex.Pattern;

/** Xaritani ko'p odam to'ldirgan: apostrof har xil, orasida ko'rinmas belgilar uchraydi. */
final class MapText {

    private static final Pattern APOSTROPHE = Pattern.compile("[\\u2018\\u2019\\u02BB\\u02BC`]");
    private static final Pattern INVISIBLE = Pattern.compile("\\p{Cf}");

    private MapText() {}

    static String tidy(String text) {
        return INVISIBLE.matcher(APOSTROPHE.matcher(text).replaceAll("'")).replaceAll("").strip();
    }
}
