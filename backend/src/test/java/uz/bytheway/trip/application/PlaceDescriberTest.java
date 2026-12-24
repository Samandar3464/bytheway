package uz.bytheway.trip.application;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.Optional;
import org.junit.jupiter.api.Test;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.application.AddressBook.Address;

class PlaceDescriberTest {

    private static final GeoPoint POINT = new GeoPoint(41.3, 69.2);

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
        assertThat(describe(new Address(null, "12A", "IT Park"), null)).contains("IT Park");
        assertThat(describe(new Address(null, "12A", null), null)).isEmpty();
    }

    private static Optional<String> describe(Address address, String nearestStreet) {
        return new PlaceDescriber(point -> address, point -> Optional.ofNullable(nearestStreet))
                .describe(POINT);
    }
}
