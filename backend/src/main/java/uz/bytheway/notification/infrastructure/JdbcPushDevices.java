package uz.bytheway.notification.infrastructure;

import java.util.List;
import java.util.UUID;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.stereotype.Repository;
import uz.bytheway.notification.application.PushDevices;

@Repository
class JdbcPushDevices implements PushDevices {

    private final JdbcClient jdbc;

    JdbcPushDevices(JdbcClient jdbc) {
        this.jdbc = jdbc;
    }

    @Override
    public void assign(String installationId, UUID userId) {
        jdbc.sql(
                        "insert into push_devices (installation_id, user_id) values (?, ?)"
                                + " on conflict (installation_id)"
                                + " do update set user_id = excluded.user_id")
                .params(installationId, userId)
                .update();
    }

    @Override
    public List<String> findByUser(UUID userId) {
        return jdbc.sql("select installation_id from push_devices where user_id = ?")
                .param(userId)
                .query(String.class)
                .list();
    }

    @Override
    public void remove(String installationId) {
        jdbc.sql("delete from push_devices where installation_id = ?")
                .param(installationId)
                .update();
    }

    @Override
    public void removeAll(UUID userId) {
        jdbc.sql("delete from push_devices where user_id = ?").param(userId).update();
    }
}
