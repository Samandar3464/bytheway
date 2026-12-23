package uz.bytheway.driver.domain;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import jakarta.persistence.Version;
import java.util.UUID;

@Entity
@Table(name = "vehicles")
class Vehicle {

    @Id private UUID id;
    private String model;
    private String plate;
    private String color;
    private int seats;
    @Version private Long version;

    protected Vehicle() {}

    Vehicle(VehicleDetails details) {
        id = UUID.randomUUID();
        change(details);
    }

    final void change(VehicleDetails details) {
        model = details.model();
        plate = details.plate();
        color = details.color();
        seats = details.seats();
    }

    UUID id() {
        return id;
    }

    VehicleDetails details() {
        return new VehicleDetails(model, plate, color, seats);
    }
}
