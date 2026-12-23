package uz.bytheway.notification.infrastructure;

import java.io.IOException;
import java.net.http.HttpClient;
import java.nio.file.Files;
import java.nio.file.Path;
import java.time.Clock;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.web.client.RestClient;
import tools.jackson.databind.json.JsonMapper;
import uz.bytheway.notification.application.PushGateway;

@Configuration
class PushConfig {

    private static final Logger log = LoggerFactory.getLogger(PushConfig.class);

    /** Kalitsiz server ham ishlaydi, faqat yopiq ilovaga xabar bormaydi. */
    @Bean
    PushGateway pushGateway(PushProperties properties, JsonMapper json, Clock clock)
            throws IOException {
        Path file = properties.credentialsFile();
        if (file == null || !Files.isRegularFile(file)) {
            log.warn("Firebase kaliti topilmadi, push o'chiq");
            return (installationId, message) -> PushGateway.Result.FAILED;
        }
        ServiceAccount account = json.readValue(Files.readString(file), ServiceAccount.class);
        RestClient http = httpClient(properties);
        return new FcmPushGateway(
                http, new GoogleAccessTokens(http, account, clock), account, properties);
    }

    private static RestClient httpClient(PushProperties properties) {
        HttpClient http =
                HttpClient.newBuilder().connectTimeout(properties.connectTimeout()).build();
        JdkClientHttpRequestFactory requests = new JdkClientHttpRequestFactory(http);
        requests.setReadTimeout(properties.readTimeout());
        return RestClient.builder().requestFactory(requests).build();
    }
}
