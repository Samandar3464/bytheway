package uz.bytheway.trip.application;

import java.util.Optional;
import java.util.stream.Collectors;
import java.util.stream.Stream;
import org.springframework.stereotype.Service;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.application.AddressBook.Address;

/** Nuqtani "Amir Temur ko'chasi 108, Korzinka" ko'rinishida ataydi. */
@Service
public class PlaceDescriber {

    private final AddressBook addresses;
    private final PlaceNames streets;

    PlaceDescriber(AddressBook addresses, PlaceNames streets) {
        this.addresses = addresses;
        this.streets = streets;
    }

    /**
     * Ko'cha servisi ishlamasa ham xaritadan topilgani beriladi, lekin to'liq emasligi aytiladi.
     */
    public Description describe(GeoPoint point) {
        Address address = addresses.find(point);
        try {
            return new Description(nameOf(address, streetOf(point, address)), true);
        } catch (PlaceNames.Unavailable exception) {
            return new Description(nameOf(address, Optional.empty()), false);
        }
    }

    /** Raqam boshqa ko'chaniki bo'lib qolmasin: binoning o'z ko'chasi yo'lnikidan ustun. */
    private Optional<String> streetOf(GeoPoint point, Address address) {
        return Optional.ofNullable(address.street()).or(() -> streets.nearestStreet(point));
    }

    private static String nameOf(Address address, Optional<String> street) {
        Optional<String> streetWithNumber =
                address.houseNumber() == null
                        ? street
                        : street.map(name -> name + " " + address.houseNumber());
        String parts =
                Stream.concat(
                                streetWithNumber.stream(),
                                Optional.ofNullable(address.landmark()).stream())
                        .distinct()
                        .collect(Collectors.joining(", "));
        return parts.isEmpty() ? null : parts;
    }

    /**
     * @param name atrofda na ko'cha, na bino nomi topilmasa, {@code null}
     * @param complete {@code false} bo'lsa, keyinroq qayta so'ralsa to'liqroq nom chiqishi mumkin
     */
    public record Description(String name, boolean complete) {}
}
