package uz.bytheway.driver;

import java.util.UUID;

public record VehicleSummary(UUID id, String model, String color, int seats) {}
