package uz.bytheway.mapusage.infrastructure;

import java.time.LocalDate;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;
import uz.bytheway.mapusage.application.MapOpenings;

@Repository
class JdbcMapOpenings implements MapOpenings {

    private final JdbcClient jdbc;

    JdbcMapOpenings(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public boolean add(LocalDate day, UUID userId) {
        return jdbc.sql(
                                "insert into map_openings (day, user_id) values (?, ?) on conflict do nothing")
                        .param(day)
                        .param(userId)
                        .update()
                > 0;
    }

    @Override
    public int countUsers(LocalDate day) {
        return jdbc.sql("select count(*) from map_openings where day = ?")
                .param(day)
                .query(Integer.class)
                .single();
    }

    @Override
    public boolean markAlerted(LocalDate day) {
        return jdbc.sql("insert into map_usage_alerts (day) values (?) on conflict do nothing")
                        .param(day)
                        .update()
                > 0;
    }

    @Override
    public void deleteBefore(LocalDate day) {
        jdbc.sql("delete from map_openings where day < ?").param(day).update();
        jdbc.sql("delete from map_usage_alerts where day < ?").param(day).update();
    }
}
