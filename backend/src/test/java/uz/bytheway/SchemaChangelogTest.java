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
        jdbc.sql("drop table databasechangelog").update();

        liquibase.afterPropertiesSet();

        assertThat(
                        jdbc.sql("select distinct exectype from databasechangelog")
                                .query(String.class)
                                .list())
                .containsExactly("MARK_RAN");
        assertThat(
                        jdbc.sql("select count(*) from vehicles where id = ?")
                                .param(vehicleId)
                                .query(Long.class)
                                .single())
                .isEqualTo(1);
    }
}
