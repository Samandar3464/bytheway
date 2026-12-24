package uz.bytheway.driver;

import java.util.UUID;

/** Administrator haydovchining ruxsatini qaytarib oldi, ochiq safarlari ham bekor bo'ladi. */
public record DriverRevoked(UUID driverId) {}
