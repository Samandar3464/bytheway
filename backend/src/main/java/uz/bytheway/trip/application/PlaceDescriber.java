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

    /** Atrofda na ko'cha, na bino nomi topilmasa, bo'sh. */
    public Optional<String> describe(GeoPoint point) {
        Address address = addresses.find(point);
        String parts =
                Stream.concat(
                                streetWithNumber(point, address).stream(),
                                Optional.ofNullable(address.landmark()).stream())
                        .distinct()
                        .collect(Collectors.joining(", "));
        return parts.isEmpty() ? Optional.empty() : Optional.of(parts);
    }

    /** Raqam boshqa ko'chaniki bo'lib qolmasin: binoning o'z ko'chasi yo'lnikidan ustun. */
    private Optional<String> streetWithNumber(GeoPoint point, Address address) {
        Optional<String> street =
                Optional.ofNullable(address.street()).or(() -> streets.nearestStreet(point));
        return address.houseNumber() == null
                ? street
                : street.map(name -> name + " " + address.houseNumber());
    }
}
