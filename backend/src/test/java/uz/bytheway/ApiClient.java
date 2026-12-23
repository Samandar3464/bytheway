package uz.bytheway;

import com.jayway.jsonpath.JsonPath;
import java.util.HexFormat;
import java.util.UUID;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.stereotype.Component;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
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

    /** Hujjatlarini yuborib, administrator tasdiqlagan haydovchi. */
    public Session loginApprovedDriver() throws Exception {
        Session driver = loginNewUser();
        byte[] image = HexFormat.of().parseHex("ffd8ffe000104a46494600");
        String verification =
                mvc.perform(
                                MockMvcRequestBuilders.multipart("/api/v1/driver/verification")
                                        .file(new MockMultipartFile("driverLicense", image))
                                        .file(new MockMultipartFile("vehicleRegistration", image))
                                        .param("model", "Cobalt")
                                        .param("plate", "01A123BC")
                                        .param("color", "Oq")
                                        .param("seats", "4")
                                        .header(HttpHeaders.AUTHORIZATION, driver.authorization()))
                        .andReturn()
                        .getResponse()
                        .getContentAsString();
        String id = JsonPath.read(verification, "$.id");
        post(loginAdmin(), "/api/v1/admin/driver-verifications/" + id + "/approve", "{}");
        return driver;
    }

    public ResultActions post(Session session, String path, String body) throws Exception {
        return mvc.perform(
                MockMvcRequestBuilders.post(path)
                        .header(HttpHeaders.AUTHORIZATION, session.authorization())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body));
    }

    public ResultActions put(Session session, String path, String body) throws Exception {
        return mvc.perform(
                MockMvcRequestBuilders.put(path)
                        .header(HttpHeaders.AUTHORIZATION, session.authorization())
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body));
    }

    public ResultActions get(Session session, String path) throws Exception {
        return mvc.perform(
                MockMvcRequestBuilders.get(path)
                        .header(HttpHeaders.AUTHORIZATION, session.authorization()));
    }

    public static String idOf(ResultActions result) throws Exception {
        return JsonPath.read(result.andReturn().getResponse().getContentAsString(), "$.id");
    }

    public static String loginBody(String idToken) {
        return "{\"idToken\":\"%s\"}".formatted(idToken);
    }

    public record Session(String authorization, String refreshToken) {}
}
