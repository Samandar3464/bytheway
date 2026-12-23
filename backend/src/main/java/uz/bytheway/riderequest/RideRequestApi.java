package uz.bytheway.riderequest;

import java.util.UUID;

/** Boshqa modullar yo'lovchi e'loniga faqat shu interfeys orqali murojaat qiladi. */
public interface RideRequestApi {

    /** Faqat egasiga va faqat ochiq e'lonni beradi. */
    OpenRideRequest requireOpen(UUID requestId, UUID passengerId);
}
