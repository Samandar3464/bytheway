package uz.bytheway;

import com.jayway.jsonpath.JsonPath;
import java.awt.image.BufferedImage;
import java.io.ByteArrayOutputStream;
import java.util.HexFormat;
import java.util.Locale;
import java.util.UUID;
import javax.imageio.ImageIO;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.stereotype.Component;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;
import uz.bytheway.identity.application.BotUser;
import uz.bytheway.identity.application.LoginBotConversation;

/** Testlardagi takroriy kirish amallari. */
@Component
public class ApiClient {

    public static final String ADMIN_PHONE = "+998900000001";
    private static final String LOGIN_REQUESTS = "/api/v1/auth/login-requests";

    private final MockMvc mvc;
    private final FakeLoginBot bot;
    private final LoginBotConversation conversation;

    ApiClient(MockMvc mvc, FakeLoginBot bot, LoginBotConversation conversation) {
        this.mvc = mvc;
        this.bot = bot;
        this.conversation = conversation;
    }

    public Session loginNewUser() throws Exception {
        return login(UUID.randomUUID().toString(), "+998901112233");
    }

    public Session loginAdmin() throws Exception {
        return login("admin", ADMIN_PHONE);
    }

    /** Raqamini botda tasdiqlab kirgan foydalanuvchi. */
    public Session login(String subject, String phone) throws Exception {
        String body = confirmLogin(subject, phone).andReturn().getResponse().getContentAsString();
        return new Session(
                "Bearer " + JsonPath.read(body, "$.accessToken"),
                JsonPath.read(body, "$.refreshToken"));
    }

    public ResultActions confirmLogin(String subject, String phone) throws Exception {
        String requestId = idOf(startLogin(phone));
        proveInBot(subject, phone, requestId);
        return enterCode(requestId, bot.codeSentTo(subject));
    }

    public ResultActions startLogin(String phone) throws Exception {
        return postAnonymously(LOGIN_REQUESTS, "{\"phone\":\"%s\"}".formatted(phone));
    }

    /** Odam botda Start bosadi va o'z raqamini ulashadi. */
    public void proveInBot(String subject, String phone, String requestId) {
        BotUser user = new BotUser(subject, "Ali", Locale.of("uz"));
        conversation.started(user, UUID.fromString(requestId));
        conversation.contactShared(user, subject, phone);
    }

    public ResultActions enterCode(String requestId, String code) throws Exception {
        return postAnonymously(
                LOGIN_REQUESTS + "/" + requestId + "/confirm", "{\"code\":\"%s\"}".formatted(code));
    }

    /** Har kirish boshqa telefondan: umumiy manzil so'rovlar chegarasiga yetib qolardi. */
    private ResultActions postAnonymously(String path, String body) throws Exception {
        return postFrom("client-" + UUID.randomUUID(), path, body);
    }

    public ResultActions postFrom(String address, String path, String body) throws Exception {
        return mvc.perform(
                MockMvcRequestBuilders.post(path)
                        .remoteAddress(address)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(body));
    }

    /** Hujjatlarini yuborib, administrator tasdiqlagan haydovchi. */
    public Session loginApprovedDriver() throws Exception {
        Session driver = loginNewUser();
        reviewDriver(applyAsDriver(driver), "approve", "{}");
        return driver;
    }

    /** Haydovchi arizasini yuborib, uning ID'sini qaytaradi. */
    public String applyAsDriver(Session driver) throws Exception {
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
        return JsonPath.read(verification, "$.id");
    }

    public ResultActions reviewDriver(String verificationId, String decision, String body)
            throws Exception {
        String path = "/api/v1/admin/driver-verifications/" + verificationId + "/" + decision;
        return post(loginAdmin(), path, body);
    }

    /** Profil rasmini qo'yib, uning ID'sini qaytaradi. */
    public String uploadPhoto(Session session) throws Exception {
        ByteArrayOutputStream photo = new ByteArrayOutputStream();
        ImageIO.write(new BufferedImage(10, 10, BufferedImage.TYPE_INT_RGB), "jpg", photo);
        String profile =
                mvc.perform(
                                MockMvcRequestBuilders.multipart(HttpMethod.PUT, "/api/v1/me/photo")
                                        .file(new MockMultipartFile("photo", photo.toByteArray()))
                                        .header(HttpHeaders.AUTHORIZATION, session.authorization()))
                        .andReturn()
                        .getResponse()
                        .getContentAsString();
        return JsonPath.read(profile, "$.photoId");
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

    public ResultActions delete(Session session, String path) throws Exception {
        return mvc.perform(
                MockMvcRequestBuilders.delete(path)
                        .header(HttpHeaders.AUTHORIZATION, session.authorization()));
    }

    public static String idOf(ResultActions result) throws Exception {
        return JsonPath.read(result.andReturn().getResponse().getContentAsString(), "$.id");
    }

    public record Session(String authorization, String refreshToken) {}
}
