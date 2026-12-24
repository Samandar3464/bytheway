package uz.bytheway.trip.application;

import uz.bytheway.shared.GeoPoint;

/** Binolarning raqami va nomi. */
public interface AddressBook {

    /** Yaqin atrofda hech narsa bo'lmasa, maydonlari bo'sh. */
    Address find(GeoPoint point);

    /**
     * @param street raqam tegishli ko'cha, xaritada yozilmagan bo'lsa {@code null}
     * @param houseNumber yaqin atrofda raqamli bino bo'lmasa, {@code null}
     * @param landmark bino yoki undagi tashkilot nomi, bo'lmasa {@code null}
     */
    record Address(String street, String houseNumber, String landmark) {}
}
