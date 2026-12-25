package uz.bytheway;

import static org.assertj.core.api.Assertions.assertThat;

import java.util.UUID;
import liquibase.integration.spring.SpringLiquibase;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;

@IntegrationTest
class SchemaChangelogTest {

    @Autowired SpringLiquibase liquibase;
    @Autowired JdbcClient jdbc;

    @Test
    void keepsDataOfDatabaseCreatedBeforeLiquibase() throws Exception {
        UUID vehicleId = UUID.randomUUID();
        jdbc.sql("insert into vehicles values (?, 'Cobalt', '01A123BC', 'oq', 4, 0)")
                .param(vehicleId)
                .update();
        // Liquibase'dan oldingi bazada faqat dastlabki uch fayl jadvallari bor edi
        jdbc.sql("alter table saved_routes drop column seats").update();
        jdbc.sql("alter table ride_requests drop column expiry_reminded").update();
        jdbc.sql(
                        "drop table event_publication, map_places, map_places_source, admin_actions, saved_requests, map_openings, map_usage_alerts, app_settings, request_counts, login_requests, push_devices, complaints, ratings, trip_positions, bookings,"
                                + " offers, databasechangelog")
                .update();
        // users jadvali photos ga bog'langan, shuning uchun u oxirida o'chadi
        jdbc.sql(
                        "drop index trips_one_active_idx, users_phone_idx, users_administrators_idx,"
                                + " trips_recent_idx, ride_requests_recent_idx,"
                                + " ride_requests_hidden_idx")
                .update();
        jdbc.sql(
                        "alter table users drop column block_reason, drop column blocked_by,"
                                + " drop column blocked_at, drop column photo_id,"
                                + " drop column last_name, drop column birth_date,"
                                + " add column photo_url text")
                .update();

        jdbc.sql("drop table photos").update();

        liquibase.afterPropertiesSet();

        assertThat(
                        jdbc.sql("select exectype from databasechangelog order by orderexecuted")
                                .query(String.class)
                                .list())
                .containsExactly(
                        "MARK_RAN",
                        "MARK_RAN",
                        "MARK_RAN",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED",
                        "EXECUTED");
        assertThat(
                        jdbc.sql("select count(*) from vehicles where id = ?")
                                .param(vehicleId)
                                .query(Long.class)
                                .single())
                .isEqualTo(1);
    }
}
