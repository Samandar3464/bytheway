package uz.bytheway.trip.web;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.trip.application.DriverRadius;

@RestController
@RequestMapping("/api/v1/driver-radius")
class DriverRadiusController {

    private final DriverRadius radius;

    DriverRadiusController(DriverRadius radius) {
        this.radius = radius;
    }

    @GetMapping
    DriverRadius.Limits limits() {
        return radius.limits();
    }
}
