package uz.bytheway.driver;

import java.util.UUID;

/** Davlat raqami yo'lovchiga faqat kelishuvdan keyin ko'rsatiladi. */
public record VehicleSummary(UUID id, String model, String color, String plate, int seats) {}
