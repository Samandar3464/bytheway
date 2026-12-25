package uz.bytheway.trip.web;

import jakarta.validation.Valid;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.shared.web.RequestLimit;
import uz.bytheway.trip.application.PlaceDescriber;

@RestController
@RequestMapping("/api/v1/place-names")
class PlaceNameController {

    private final PlaceDescriber places;

    PlaceNameController(PlaceDescriber places) {
        this.places = places;
    }

    /** Aniq koordinata manzil qatorida logga tushmasligi uchun GET emas, POST. */
    @RequestLimit(RequestLimit.Action.PLACE_NAME)
    @PostMapping
    PlaceName find(@Valid @RequestBody GeoPoint point) {
        return new PlaceName(places.describe(point).orElse(null));
    }

    /**
     * @param name ko'cha, bino raqami va nomi, hech biri topilmasa, {@code null}
     */
    record PlaceName(String name) {}
}
