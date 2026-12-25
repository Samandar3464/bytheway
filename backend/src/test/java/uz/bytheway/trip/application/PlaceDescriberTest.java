package uz.bytheway.trip.application;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.Optional;
import org.junit.jupiter.api.Test;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.application.AddressBook.Address;
import uz.bytheway.trip.application.PlaceDescriber.Description;

class PlaceDescriberTest {

    private static final GeoPoint POINT = new GeoPoint(41.3, 69.2);
    private static final String NO_STREET = null;

    @Test
    void namesStreetNumberAndLandmark() {
        assertThat(describe(new Address("Oybek ko'chasi", "12A", "Korzinka"), "Nukus ko'chasi"))
                .contains("Oybek ko'chasi 12A, Korzinka");
    }

    @Test
    void takesNearestStreetWhenBuildingHasNone() {
        assertThat(describe(new Address(null, "12A", null), "Nukus ko'chasi"))
                .contains("Nukus ko'chasi 12A");
        assertThat(describe(new Address(null, null, "IT Park"), "Nukus ko'chasi"))
                .contains("Nukus ko'chasi, IT Park");
    }

    @Test
    void leavesOutNumberWithoutStreet() {
        assertThat(describe(new Address(null, "12A", "IT Park"), NO_STREET)).isEqualTo("IT Park");
        assertThat(describe(new Address(null, "12A", null), NO_STREET)).isNull();
    }

    @Test
    void saysThatNameIsIncompleteWhenStreetsAreUnavailable() {
        PlaceNames broken =
                point -> {
                    throw new PlaceNames.Unavailable(new IllegalStateException());
                };

        assertThat(describe(new Address(null, "12A", "IT Park"), broken))
                .isEqualTo(new Description("IT Park", false));
        assertThat(describe(new Address("Oybek ko'chasi", "12A", null), broken))
                .isEqualTo(new Description("Oybek ko'chasi 12A", true));
    }

    private static String describe(Address address, String nearestStreet) {
        return describe(address, point -> Optional.ofNullable(nearestStreet)).name();
    }

    private static Description describe(Address address, PlaceNames streets) {
        return new PlaceDescriber(point -> address, streets).describe(POINT);
    }
}
