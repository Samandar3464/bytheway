package uz.bytheway.shared.web;

import java.lang.annotation.ElementType;
import java.lang.annotation.Retention;
import java.lang.annotation.RetentionPolicy;
import java.lang.annotation.Target;

/** Bitta odam bu amalni belgilangan vaqtda nechta marta bajarishi cheklangan. */
@Target(ElementType.METHOD)
@Retention(RetentionPolicy.RUNTIME)
public @interface RequestLimit {

    Action value();

    /** Chegarasi {@code app.request-limits} da turadi. */
    enum Action {
        LOGIN,
        LISTING,
        OFFER,
        PHOTO,
        SEARCH,
        PLACE_NAME,
        DOCUMENT
    }
}
