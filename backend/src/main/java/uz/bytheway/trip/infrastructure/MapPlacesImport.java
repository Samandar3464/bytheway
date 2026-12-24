package uz.bytheway.trip.infrastructure;

import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Instant;
import java.time.OffsetDateTime;
import java.time.ZoneOffset;
import java.time.temporal.ChronoUnit;
import java.util.Iterator;
import java.util.List;
import java.util.Objects;
import java.util.Optional;
import java.util.Set;
import java.util.concurrent.TimeUnit;
import java.util.stream.Gatherers;
import java.util.stream.Stream;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.support.TransactionTemplate;
import tools.jackson.databind.JsonNode;
import tools.jackson.databind.json.JsonMapper;

/** Xaritadan ajratilgan joylarni bazaga yuklaydi. Fayl keyin paydo bo'lsa ham o'zi topadi. */
@Component
class MapPlacesImport {

    private static final Logger log = LoggerFactory.getLogger(MapPlacesImport.class);

    private static final int BATCH = 1_000;

    /** Nomi bor hamma narsa mo'ljal emas: mahalla yoki tuman chegarasi butun shaharni qoplaydi. */
    private static final Set<String> LANDMARK_KEYS =
            Set.of(
                    "shop",
                    "amenity",
                    "office",
                    "tourism",
                    "leisure",
                    "healthcare",
                    "historic",
                    "building",
                    "aeroway");

    private static final Set<String> MINOR_AMENITIES =
            Set.of(
                    "atm",
                    "bench",
                    "drinking_water",
                    "parking_entrance",
                    "parking_space",
                    "payment_terminal",
                    "recycling",
                    "toilets",
                    "vending_machine",
                    "waste_disposal");

    private static final String INSERT =
            """
            insert into map_places (osm_id, area, street, house_number, name)
            values (?, ST_GeomFromGeoJSON(?)::geography, ?, ?, ?)
            """;

    private final MapPlacesProperties properties;
    private final JdbcClient jdbc;
    private final JdbcTemplate batches;
    private final TransactionTemplate transaction;
    private final JsonMapper json;

    MapPlacesImport(
            MapPlacesProperties properties,
            JdbcClient jdbc,
            JdbcTemplate batches,
            TransactionTemplate transaction,
            JsonMapper json) {
        this.properties = properties;
        this.jdbc = jdbc;
        this.batches = batches;
        this.transaction = transaction;
        this.json = json;
    }

    @Scheduled(fixedDelay = 10, timeUnit = TimeUnit.MINUTES)
    void refresh() throws IOException {
        if (properties.file().isBlank()) return;
        Path file = Path.of(properties.file());
        if (Files.exists(file)) load(file);
    }

    /** Yuklanayotganda odamlar eski ro'yxatni ko'rib turadi. */
    void load(Path file) throws IOException {
        // Baza mikrosekundgacha saqlaydi, fayl tizimi esa undan aniqroq bo'lishi mumkin
        Instant modifiedAt =
                Files.getLastModifiedTime(file).toInstant().truncatedTo(ChronoUnit.MICROS);
        if (isLoaded(modifiedAt)) return;
        try (Stream<String> lines = Files.lines(file)) {
            transaction.executeWithoutResult(status -> replaceWith(lines, modifiedAt));
        }
    }

    private void replaceWith(Stream<String> lines, Instant modifiedAt) {
        // Ikki server bir vaqtda ishga tushsa, ikkinchisi kutadi va qayta yuklamaydi
        jdbc.sql("lock table map_places_source in exclusive mode").update();
        if (isLoaded(modifiedAt)) return;
        jdbc.sql("delete from map_places").update();
        Iterator<List<Object[]>> rows =
                lines.map(json::readTree)
                        .map(MapPlacesImport::toRow)
                        .flatMap(Optional::stream)
                        .gather(Gatherers.windowFixed(BATCH))
                        .iterator();
        int loaded = 0;
        while (rows.hasNext()) {
            List<Object[]> batch = rows.next();
            batches.batchUpdate(INSERT, batch);
            loaded += batch.size();
        }
        jdbc.sql(
                        """
                        insert into map_places_source (file_modified_at) values (:modifiedAt)
                        on conflict (single_row) do update set file_modified_at = :modifiedAt
                        """)
                .param("modifiedAt", utc(modifiedAt))
                .update();
        log.info("Xaritadan {} ta bino va tashkilot yuklandi", loaded);
    }

    private boolean isLoaded(Instant modifiedAt) {
        return jdbc.sql("select count(*) from map_places_source where file_modified_at = :at")
                        .param("at", utc(modifiedAt))
                        .query(Integer.class)
                        .single()
                == 1;
    }

    private static Optional<Object[]> toRow(JsonNode feature) {
        JsonNode tags = feature.path("properties");
        String houseNumber = text(tags, "addr:housenumber");
        String name = isLandmark(tags) ? firstOf(tags, "name:uz", "name") : null;
        if (houseNumber == null && name == null) return Optional.empty();
        return Optional.of(
                new Object[] {
                    feature.path("id").asString(),
                    feature.path("geometry").toString(),
                    firstOf(tags, "addr:street", "addr:place"),
                    houseNumber,
                    name
                });
    }

    private static boolean isLandmark(JsonNode tags) {
        return (LANDMARK_KEYS.stream().anyMatch(tags::has) || isStation(tags))
                && !MINOR_AMENITIES.contains(tags.path("amenity").asString(""));
    }

    /** Bekat ko'pincha yo'lning narigi tomonidagi joy nomi bilan ataladi va odamni adashtiradi. */
    private static boolean isStation(JsonNode tags) {
        return tags.path("public_transport").asString("").equals("station")
                || tags.path("railway").asString("").equals("station");
    }

    private static String firstOf(JsonNode tags, String... keys) {
        return Stream.of(keys)
                .map(key -> text(tags, key))
                .filter(Objects::nonNull)
                .findFirst()
                .orElse(null);
    }

    private static String text(JsonNode tags, String key) {
        String value = MapText.tidy(tags.path(key).asString(""));
        return value.isEmpty() ? null : value;
    }

    private static OffsetDateTime utc(Instant instant) {
        return instant.atOffset(ZoneOffset.UTC);
    }
}
