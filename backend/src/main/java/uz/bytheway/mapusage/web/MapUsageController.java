package uz.bytheway.mapusage.web;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.mapusage.application.MapUsageService;

/** Administrator huquqi /api/v1/admin/** uchun SecurityConfig'da tekshiriladi. */
@RestController
@RequestMapping("/api/v1/admin/map-usage")
class MapUsageController {

    private final MapUsageService service;

    MapUsageController(MapUsageService service) {
        this.service = service;
    }

    @GetMapping
    MapUsage today() {
        return new MapUsage(service.countUsersToday());
    }

    record MapUsage(int usersToday) {}
}
