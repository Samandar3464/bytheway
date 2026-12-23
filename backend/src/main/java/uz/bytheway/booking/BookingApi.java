package uz.bytheway.booking;

import java.util.Collection;
import java.util.Map;
import java.util.UUID;

/** Boshqa modullar kelishuvlarga faqat shu interfeys orqali murojaat qiladi. */
public interface BookingApi {

    /** Chaqiruvchi safarni qulflab, bo'sh o'rinni tekshirgan bo'lishi shart. */
    UUID book(NewBooking booking);

    UUID requireByOffer(UUID offerId);

    /** Faqat haydovchini kutayotgan yo'lovchining o'ziga beradi. */
    AwaitedPickup requireAwaited(UUID bookingId, UUID passengerId);

    /** Kelishuvning ikkinchi tomoni, holatidan qat'i nazar. */
    UUID requireCounterpart(UUID bookingId, UUID userId);

    /** Tugagan safardagi ikkinchi tomon. Safar tugamagan bo'lsa, rad etiladi. */
    UUID requireCompanion(UUID bookingId, UUID userId);

    /** Har so'ralgan safar uchun reja qaytadi, kelishuvi yo'q safarda u bo'sh. */
    Map<UUID, SeatPlan> seatPlans(Collection<UUID> tripIds);
}
