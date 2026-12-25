package uz.bytheway.trip.application;

import org.springframework.stereotype.Component;
import uz.bytheway.shared.AppSettings;
import uz.bytheway.shared.AppSettings.Setting;
import uz.bytheway.shared.BusinessException;

/** Haydovchi radiusi: ilovada kilometr, bazada metr. */
@Component
public class DriverRadius {

    private static final int METERS_IN_KM = 1000;

    private final AppSettings settings;

    DriverRadius(AppSettings settings) {
        this.settings = settings;
    }

    int meters(Double requestedKm) {
        double km =
                requestedKm == null
                        ? settings.number(Setting.DRIVER_RADIUS_DEFAULT_KM)
                        : requestedKm;
        double min = settings.number(Setting.DRIVER_RADIUS_MIN_KM);
        double max = settings.number(Setting.DRIVER_RADIUS_MAX_KM);
        if (km < min || km > max) {
            throw new BusinessException(
                    BusinessException.Kind.INVALID,
                    "RADIUS_OUT_OF_RANGE",
                    "Radius %s km dan %s km gacha bo'lishi kerak".formatted(min, max));
        }
        return toMeters(km);
    }

    /** Administrator chegarani o'zgartirsa, ilovadagi maydon ham shunga moslashadi. */
    public Limits limits() {
        return new Limits(
                settings.number(Setting.DRIVER_RADIUS_MIN_KM),
                settings.number(Setting.DRIVER_RADIUS_MAX_KM),
                settings.number(Setting.DRIVER_RADIUS_DEFAULT_KM));
    }

    public int maxMeters() {
        return toMeters(settings.number(Setting.DRIVER_RADIUS_MAX_KM));
    }

    private static int toMeters(double km) {
        return Math.toIntExact(Math.round(km * METERS_IN_KM));
    }

    static double toKm(int meters) {
        return (double) meters / METERS_IN_KM;
    }

    public record Limits(double minKm, double maxKm, double defaultKm) {}
}
