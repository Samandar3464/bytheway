package uz.bytheway.identity;

import java.util.UUID;

public record UserSummary(UUID id, String name, String phone) {}
