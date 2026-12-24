package uz.bytheway.trip.infrastructure;

import java.net.http.HttpClient;
import org.springframework.http.client.JdkClientHttpRequestFactory;
import org.springframework.web.client.RestClient;

final class OsrmHttp {

    private OsrmHttp() {}

    static RestClient client(OsrmProperties properties) {
        HttpClient http =
                HttpClient.newBuilder().connectTimeout(properties.connectTimeout()).build();
        JdkClientHttpRequestFactory requests = new JdkClientHttpRequestFactory(http);
        requests.setReadTimeout(properties.readTimeout());
        return RestClient.builder()
                .baseUrl(properties.url().toString())
                .requestFactory(requests)
                .build();
    }
}
