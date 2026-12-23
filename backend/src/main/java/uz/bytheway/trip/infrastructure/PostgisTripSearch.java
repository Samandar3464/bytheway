package uz.bytheway.trip.infrastructure;

import java.sql.ResultSet;
import java.sql.SQLException;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.List;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import uz.bytheway.trip.PassengerRoute;
import uz.bytheway.trip.TripApi;
import uz.bytheway.trip.TripCandidate;
import uz.bytheway.trip.application.TripProperties;

@Component
class PostgisTripSearch implements TripApi {

    /**
     * Eng katta radius bo'yicha shart GiST indeksni ishlatish uchun kerak: har safarning o'z
     * radiusi qatorda turadi va indeks uni bilmaydi.
     */
    private static final String PASSING_BY =
            """
            with passenger as materialized (
                select ST_MakePoint(:pickupLon, :pickupLat)::geography as pickup,
                       ST_MakePoint(:dropoffLon, :dropoffLat)::geography as dropoff
            ), nearby as materialized (
                select t.*, p.pickup, p.dropoff
                from trips t
                cross join passenger p
                where t.status = 'PLANNED'
                  and t.driver_id <> :passengerId
                  and t.seats >= :partySize
                  and t.departs_at <= :latestPickup
                  and t.departs_at + make_interval(secs => t.duration_s) >= :earliestPickup
                  and ST_DWithin(t.route, ST_MakePoint(:pickupLon, :pickupLat)::geography, :maxRadius)
                  and ST_DWithin(t.route, ST_MakePoint(:dropoffLon, :dropoffLat)::geography, :maxRadius)
                  and ST_DWithin(t.route, p.pickup, t.radius_m)
                  and ST_DWithin(t.route, p.dropoff, t.radius_m)
            ), located as (
                select n.*,
                       ST_LineLocatePoint(n.route, n.pickup) as pickup_at_route,
                       ST_LineLocatePoint(n.route, n.dropoff) as dropoff_at_route,
                       ST_Distance(n.route, n.pickup) as pickup_distance,
                       ST_Distance(n.route, n.dropoff) as dropoff_distance
                from nearby n
            ), timed as (
                select l.*,
                       departs_at + make_interval(secs => duration_s * pickup_at_route) as pickup_time
                from located l
                where pickup_at_route < dropoff_at_route
            )
            select id, driver_id, price_per_person, seats, radius_m, departs_at, pickup_time,
                   pickup_distance, dropoff_distance
            from timed
            where pickup_time between :earliestPickup and :latestPickup
            order by pickup_distance + dropoff_distance, id
            limit :limit
            """;

    private final JdbcClient jdbc;
    private final TripProperties properties;

    PostgisTripSearch(JdbcClient jdbc, TripProperties properties) {
        this.jdbc = jdbc;
        this.properties = properties;
    }

    @Override
    @Transactional(readOnly = true)
    public List<TripCandidate> findPassingBy(PassengerRoute passenger, int limit) {
        return jdbc.sql(PASSING_BY)
                .param("pickupLon", passenger.pickup().lon())
                .param("pickupLat", passenger.pickup().lat())
                .param("dropoffLon", passenger.dropoff().lon())
                .param("dropoffLat", passenger.dropoff().lat())
                .param("passengerId", passenger.passengerId())
                .param("partySize", passenger.partySize())
                .param("earliestPickup", utc(passenger.earliestPickup()))
                .param("latestPickup", utc(passenger.latestPickup()))
                .param("maxRadius", properties.maxRadiusMeters())
                .param("limit", limit)
                .query(PostgisTripSearch::toCandidate)
                .list();
    }

    private static TripCandidate toCandidate(ResultSet row, int rowNumber) throws SQLException {
        return new TripCandidate(
                row.getObject("id", UUID.class),
                row.getObject("driver_id", UUID.class),
                row.getLong("price_per_person"),
                row.getInt("seats"),
                row.getInt("radius_m"),
                instant(row, "departs_at"),
                instant(row, "pickup_time"),
                (int) Math.round(row.getDouble("pickup_distance")),
                (int) Math.round(row.getDouble("dropoff_distance")));
    }

    private static OffsetDateTime utc(Instant instant) {
        return instant.atOffset(ZoneOffset.UTC);
    }

    private static Instant instant(ResultSet row, String column) throws SQLException {
        return row.getObject(column, OffsetDateTime.class).toInstant();
    }
}
