package uz.bytheway.shared;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotNull;
import org.locationtech.jts.geom.Coordinate;
import org.locationtech.jts.geom.GeometryFactory;
import org.locationtech.jts.geom.Point;
import org.locationtech.jts.geom.PrecisionModel;

/** Xaritadagi nuqta, WGS 84. */
public record GeoPoint(
        @NotNull @DecimalMin("-90") @DecimalMax("90") Double lat,
        @NotNull @DecimalMin("-180") @DecimalMax("180") Double lon) {

    private static final int WGS84 = 4326;
    public static final GeometryFactory GEOMETRY = new GeometryFactory(new PrecisionModel(), WGS84);

    public static GeoPoint from(Point point) {
        return new GeoPoint(point.getY(), point.getX());
    }

    public Point toPoint() {
        return GEOMETRY.createPoint(new Coordinate(lon, lat));
    }

    /** Aniq joylashuv logga tushmasligi kerak, record'ning standart matni esa uni ochib beradi. */
    @Override
    public String toString() {
        return "GeoPoint[yashirilgan]";
    }
}
