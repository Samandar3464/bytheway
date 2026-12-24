package uz.bytheway.trip.web;

import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.application.PlaceNames;

@RestController
@RequestMapping("/api/v1/place-names")
class PlaceNameController {

    private final PlaceNames places;

    PlaceNameController(PlaceNames places) {
        this.places = places;
    }

    /** Aniq koordinata manzil qatorida logga tushmasligi uchun GET emas, POST. */
    @PostMapping
    PlaceName find(@Valid @RequestBody GeoPoint point) {
        return new PlaceName(places.nearestStreet(point).orElse(null));
    }

    /**
     * @param name yaqin atrofda nomli ko'cha topilmasa, {@code null}
     */
    record PlaceName(String name) {}
}
