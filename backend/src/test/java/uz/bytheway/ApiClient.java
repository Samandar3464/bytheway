package uz.bytheway;

import com.jayway.jsonpath.JsonPath;
import java.util.UUID;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

/** Testlardagi takroriy kirish amallari. */
@Component
public class ApiClient {

    public static final String ADMIN_PHONE = "+998900000001";

    private final MockMvc mvc;
    private final FakeTelegram telegram;

    ApiClient(MockMvc mvc, FakeTelegram telegram) {
        this.mvc = mvc;
        this.telegram = telegram;
    }

    public Session loginNewUser() throws Exception {
        return login(UUID.randomUUID().toString(), "+998901112233");
    }

    public Session loginAdmin() throws Exception {
        return login("admin", ADMIN_PHONE);
    }

    public Session login(String subject, String phone) throws Exception {
        String body =
                mvc.perform(
                                MockMvcRequestBuilders.post("/api/v1/auth/telegram")
                                        .contentType(MediaType.APPLICATION_JSON)
                                        .content(loginBody(telegram.tokenFor(subject, phone))))
                        .andReturn()
                        .getResponse()
                        .getContentAsString();
        return new Session(
                "Bearer " + JsonPath.read(body, "$.accessToken"),
                JsonPath.read(body, "$.refreshToken"));
    }

    public static String loginBody(String idToken) {
        return "{\"idToken\":\"%s\"}".formatted(idToken);
    }

    public record Session(String authorization, String refreshToken) {}
}
