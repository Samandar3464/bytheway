package uz.bytheway.identity.domain;

import java.util.Locale;

public enum Language {
    UZ,
    RU;

    public Locale locale() {
        return Locale.of(name().toLowerCase(Locale.ROOT));
    }
}
