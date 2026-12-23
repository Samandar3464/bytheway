package uz.bytheway.riderequest.infrastructure;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;
import org.locationtech.jts.io.WKBWriter;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import uz.bytheway.riderequest.DriverRoute;
import uz.bytheway.riderequest.PassengerCandidate;
import uz.bytheway.riderequest.application.PassengerSearch;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.shared.RouteSegment;

@Component
class PostgisPassengerSearch implements PassengerSearch {

    private static final String ALONG_ROUTE =
            """
            with driver as materialized (
                select ST_GeomFromWKB(:route, 4326)::geography as route
            ), nearby as materialized (
                select r.*, d.route
                from driver d
                join ride_requests r
                  on ST_DWithin(r.pickup_point, d.route, :radius)
                 and ST_DWithin(r.dropoff_point, d.route, :radius)
                where r.status = 'OPEN'
                  and r.passenger_id <> :driverId
                  and r.party_size <= :seats
                  and r.window_start <= :arriveAt
                  and r.window_end >= greatest(cast(:departAt as timestamptz), :earliestPickup)
            ), located as (
                select n.*,
                       ST_LineLocatePoint(n.route, n.pickup_point) as pickup_at_route,
                       ST_LineLocatePoint(n.route, n.dropoff_point) as dropoff_at_route
                from nearby n
            ), timed as (
                select l.*,
                       cast(:departAt as timestamptz)
                           + make_interval(secs => :durationSeconds * pickup_at_route) as pickup_time
                from located l
                where pickup_at_route < dropoff_at_route
                  and pickup_at_route >= :passed
            )
            select id, passenger_id, party_size, price_per_person, pickup_time,
                   pickup_at_route, dropoff_at_route,
                   ST_Y(pickup_point::geometry) as pickup_lat,
                   ST_X(pickup_point::geometry) as pickup_lon,
                   ST_Y(dropoff_point::geometry) as dropoff_lat,
                   ST_X(dropoff_point::geometry) as dropoff_lon
            from timed
            where pickup_time between greatest(window_start, :earliestPickup) and window_end
            order by ST_Distance(route, pickup_point) + ST_Distance(route, dropoff_point), id
            limit :limit
            """;

    private final JdbcClient jdbc;

    PostgisPassengerSearch(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public List<PassengerCandidate> findAlong(DriverRoute driver, int limit) {
        return jdbc.sql(ALONG_ROUTE)
                .param("route", new WKBWriter().write(driver.path()))
                .param("radius", driver.radiusMeters())
                .param("driverId", driver.driverId())
                .param("seats", driver.seats())
                .param("departAt", utc(driver.departAt()))
                .param("arriveAt", utc(driver.departAt().plus(driver.duration())))
                .param("durationSeconds", (double) driver.duration().toSeconds())
                .param("earliestPickup", utc(driver.earliestPickup()))
                .param("passed", driver.passedPosition())
                .param("limit", limit)
                .query(PostgisPassengerSearch::toCandidate)
                .list();
    }

    private static PassengerCandidate toCandidate(ResultSet row, int rowNumber)
            throws SQLException {
        return new PassengerCandidate(
                row.getObject("id", UUID.class),
                row.getObject("passenger_id", UUID.class),
                new GeoPoint(row.getDouble("pickup_lat"), row.getDouble("pickup_lon")),
                new GeoPoint(row.getDouble("dropoff_lat"), row.getDouble("dropoff_lon")),
                row.getInt("party_size"),
                row.getLong("price_per_person"),
                row.getObject("pickup_time", OffsetDateTime.class).toInstant(),
                new RouteSegment(
                        row.getDouble("pickup_at_route"), row.getDouble("dropoff_at_route")));
    }

    private static OffsetDateTime utc(Instant instant) {
        return instant.atOffset(ZoneOffset.UTC);
    }
}
