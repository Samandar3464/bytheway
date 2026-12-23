package uz.bytheway;

import org.springframework.boot.test.context.TestConfiguration;
import org.springframework.boot.testcontainers.service.connection.ServiceConnection;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Primary;
import org.testcontainers.postgresql.PostgreSQLContainer;
import org.testcontainers.utility.DockerImageName;

@TestConfiguration(proxyBeanMethods = false)
class TestEnvironment {

    @Bean
    @ServiceConnection
    PostgreSQLContainer postgres() {
        return new PostgreSQLContainer(
                DockerImageName.parse("postgis/postgis:18-3.6")
                        .asCompatibleSubstituteFor("postgres"));
    }

    @Bean
    @Primary
    FakeTelegram fakeTelegram() {
        return new FakeTelegram();
    }

    @Bean
    @Primary
    StraightRoads straightRoads() {
        return new StraightRoads();
    }
}
