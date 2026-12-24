package uz.bytheway.riderequest;

import java.util.UUID;

/** Yo'lovchining o'zi emas, administrator yopdi, shuning uchun yo'lovchiga ham aytiladi. */
public record RideRequestCancelledByAdmin(UUID requestId, UUID passengerId) {}
