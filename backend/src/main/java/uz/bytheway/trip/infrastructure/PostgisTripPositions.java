package uz.bytheway.trip.infrastructure;

import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.util.Optional;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Component;
import uz.bytheway.shared.GeoPoint;
import uz.bytheway.trip.application.TripPositions;

@Component
class PostgisTripPositions implements TripPositions {

    /**
     * Marshrut o'zini kesib o'tsa, eng yaqin nuqta yo'lning keyingi qismiga tushib qolishi mumkin.
     * Shuning uchun siljish o'tgan vaqtda bosib bo'ladigan masofadan oshmaydi.
     */
    private static final String ADVANCE =
            """
            update trip_positions p
            set route_position = greatest(p.route_position, least(
                    1,
                    ST_LineLocatePoint(t.route, ST_MakePoint(:lon, :lat)::geography),
                    p.route_position + (:slackMeters + :maxSpeed * greatest(0,
                        extract(epoch from cast(:now as timestamptz) - p.updated_at))) / t.distance_m)),
                last_point = ST_MakePoint(:lon, :lat)::geography,
                updated_at = :now
            from trips t
            where p.trip_id = :tripId
              and t.id = p.trip_id
              and t.driver_id = :driverId
              and t.status = 'ACTIVE'
            """;

    private static final String FIND =
            """
            select p.route_position, p.updated_at, ST_Y(p.point) as lat, ST_X(p.point) as lon
            from (
                select tp.route_position, tp.updated_at,
                       coalesce(tp.last_point, ST_LineInterpolatePoint(t.route, tp.route_position))::geometry
                           as point
                from trip_positions tp
                join trips t on t.id = tp.trip_id
                where tp.trip_id = :tripId) p
            """;

    private static final double MAX_SPEED_METERS_PER_SECOND = 40;
    private static final double GPS_SLACK_METERS = 300;

    private final JdbcClient jdbc;

    PostgisTripPositions(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void start(UUID tripId, Instant now) {
        jdbc.sql(
                        "insert into trip_positions (trip_id, route_position, updated_at)"
                                + " values (:tripId, 0, :now)")
                .param("tripId", tripId)
                .param("now", utc(now))
                .update();
    }

    @Override
    public boolean advance(UUID tripId, UUID driverId, GeoPoint location, Instant now) {
        return jdbc.sql(ADVANCE)
                        .param("lon", location.lon())
                        .param("lat", location.lat())
                        .param("slackMeters", GPS_SLACK_METERS)
                        .param("maxSpeed", MAX_SPEED_METERS_PER_SECOND)
                        .param("now", utc(now))
                        .param("tripId", tripId)
                        .param("driverId", driverId)
                        .update()
                == 1;
    }

    @Override
    public Optional<Position> find(UUID tripId) {
        return jdbc.sql(FIND)
                .param("tripId", tripId)
                .query((row, number) ->
                        new Position(
                                row.getDouble("route_position"),
                                new GeoPoint(row.getDouble("lat"), row.getDouble("lon")),
                                row.getObject("updated_at", OffsetDateTime.class).toInstant()))
                .optional();
    }

    @Override
    public void remove(UUID tripId) {
        jdbc.sql("delete from trip_positions where trip_id = :tripId")
                .param("tripId", tripId)
                .update();
    }

    private static OffsetDateTime utc(Instant instant) {
        return instant.atOffset(ZoneOffset.UTC);
    }
}
