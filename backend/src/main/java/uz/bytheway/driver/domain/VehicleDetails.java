package uz.bytheway.driver.domain;

/**
 * @param seats haydovchidan tashqari yo'lovchi o'rinlari soni
 */
public record VehicleDetails(String model, String plate, String color, int seats) {

    public VehicleDetails {
        model = model.strip();
        plate = plate.replaceAll("[\\s-]", "").toUpperCase(java.util.Locale.ROOT);
        color = color.strip();
    }
}
