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
    private static final double EARTH_RADIUS_METERS = 6_371_000;
    public static final GeometryFactory GEOMETRY = new GeometryFactory(new PrecisionModel(), WGS84);

    public static GeoPoint from(Point point) {
        return new GeoPoint(point.getY(), point.getX());
    }

    public Point toPoint() {
        return GEOMETRY.createPoint(new Coordinate(lon, lat));
    }

    /** To'g'ri chiziq bo'yicha masofa. */
    public int metersTo(GeoPoint other) {
        double latitudes = Math.toRadians(other.lat - lat) / 2;
        double longitudes = Math.toRadians(other.lon - lon) / 2;
        double haversine =
                Math.pow(Math.sin(latitudes), 2)
                        + Math.cos(Math.toRadians(lat))
                                * Math.cos(Math.toRadians(other.lat))
                                * Math.pow(Math.sin(longitudes), 2);
        return (int) Math.round(2 * EARTH_RADIUS_METERS * Math.asin(Math.sqrt(haversine)));
    }

    /** Aniq joylashuv logga tushmasligi kerak, record'ning standart matni esa uni ochib beradi. */
    @Override
    public String toString() {
        return "GeoPoint[yashirilgan]";
    }
}
