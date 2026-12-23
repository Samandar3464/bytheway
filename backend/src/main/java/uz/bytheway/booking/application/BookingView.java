package uz.bytheway.booking.application;

import java.time.Instant;
import java.util.UUID;
import uz.bytheway.booking.domain.Booking;
import uz.bytheway.booking.domain.BookingStatus;
import uz.bytheway.driver.VehicleSummary;
import uz.bytheway.identity.UserSummary;
import uz.bytheway.shared.GeoPoint;

/**
 * @param counterpartPhone kelishuv bekor qilingan bo'lsa berilmaydi
 * @param counterpartPhotoId rasm qo'yilmagan bo'lsa, {@code null}
 */
public record BookingView(
        UUID id,
        BookingStatus status,
        UUID tripId,
        boolean iAmDriver,
        String counterpartName,
        UUID counterpartPhotoId,
        String counterpartPhone,
        VehicleView vehicle,
        long pricePerPerson,
        int partySize,
        GeoPoint pickup,
        GeoPoint dropoff,
        Instant pickupAt) {

    static BookingView of(
            Booking booking, UUID viewerId, UserSummary counterpart, VehicleSummary vehicle) {
        return new BookingView(
                booking.id(),
                booking.status(),
                booking.tripId(),
                booking.driverId().equals(viewerId),
                counterpart.name(),
                counterpart.photoId(),
                booking.status() == BookingStatus.CANCELLED ? null : counterpart.phone(),
                new VehicleView(vehicle.model(), vehicle.color(), vehicle.plate()),
                booking.pricePerPerson(),
                booking.partySize(),
                booking.pickup(),
                booking.dropoff(),
                booking.pickupAt());
    }

    public record VehicleView(String model, String color, String plate) {}
}
