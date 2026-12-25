package uz.bytheway.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.List;
import java.util.Locale;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import java.util.stream.Stream;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.FakeLoginBot;
import uz.bytheway.IntegrationTest;
import uz.bytheway.identity.application.BotUser;
import uz.bytheway.identity.application.LoginBotConversation;

@IntegrationTest
class LoginApiTest {

    @Autowired ApiClient api;
    @Autowired FakeLoginBot bot;
    @Autowired LoginBotConversation conversation;
    @Autowired JdbcClient jdbc;

    private String subject;
    private String phone;

    @BeforeEach
    void newPerson() {
        subject = UUID.randomUUID().toString();
        phone = "+99894" + (1_000_000 + (int) (Math.random() * 8_999_999));
    }

    @AfterEach
    void repairBot() {
        bot.repair();
    }

    @Test
    void newPersonIsSentToTheBotFirst() throws Exception {
        ResultActions started = api.startLogin(phone);

        String id = ApiClient.idOf(started);
        started.andExpect(status().isCreated())
                .andExpect(jsonPath("$.codeSent").value(false))
                .andExpect(
                        jsonPath("$.botUrl").value("https://t.me/bytheway_test_bot?start=" + id));
    }

    @Test
    void knownPersonGetsCodeWithoutOpeningTheBot() throws Exception {
        api.login(subject, phone);

        ResultActions started = api.startLogin(phone);

        started.andExpect(jsonPath("$.codeSent").value(true));
        enterCode(ApiClient.idOf(started)).andExpect(status().isOk());
    }

    @Test
    void keepsLanguageChosenOnLoginScreen() throws Exception {
        String request = provenRequest();
        String code = bot.codeSentTo(subject);

        api.postFrom(
                        "client-" + UUID.randomUUID(),
                        "/api/v1/auth/login-requests/" + request + "/confirm",
                        "{\"code\":\"%s\",\"language\":\"RU\"}".formatted(code))
                .andExpect(status().isOk());
        api.get(api.login(subject, phone), "/api/v1/me")
                .andExpect(jsonPath("$.language").value("RU"));
    }

    @Test
    void codeWorksOnlyOnce() throws Exception {
        String request = provenRequest();

        enterCode(request).andExpect(status().isOk());
        assertExpired(enterCode(request));
    }

    @Test
    void parallelConfirmationsOpenOneSession() throws Exception {
        String request = provenRequest();
        Callable<Integer> attempt = () -> enterCode(request).andReturn().getResponse().getStatus();

        try (var executor = Executors.newFixedThreadPool(4)) {
            List<Integer> statuses =
                    executor.invokeAll(List.of(attempt, attempt, attempt, attempt)).stream()
                            .map(future -> future.resultNow())
                            .toList();
            assertThat(statuses).containsOnlyOnce(200).contains(409);
        }
    }

    @Test
    void closesRequestAfterFiveWrongCodes() throws Exception {
        String request = provenRequest();
        String wrong = bot.codeSentTo(subject).equals("000000") ? "000001" : "000000";

        for (int attempt = 0; attempt < 5; attempt++) {
            api.enterCode(request, wrong)
                    .andExpect(status().isBadRequest())
                    .andExpect(jsonPath("$.code").value("LOGIN_CODE_INVALID"));
        }

        assertExpired(enterCode(request));
    }

    @Test
    void rejectsExpiredRequest() throws Exception {
        String request = provenRequest();
        // Baza va JVM soati bir oz farq qiladi, shuning uchun muddat aniq o'tgan bo'lsin
        jdbc.sql(
                        "update login_requests set expires_at = now() - interval '1 minute'"
                                + " where id = ?::uuid")
                .param(request)
                .update();

        assertExpired(enterCode(request));
        api.proveInBot(subject, phone, request);
        assertThat(bot.lastMessage(subject)).contains("Avval ByTheWay ilovasida");
    }

    @Test
    void codeOfOneRequestDoesNotFitAnother() throws Exception {
        String stranger = ApiClient.idOf(api.startLogin(phone));
        provenRequest();

        api.enterCode(stranger, bot.codeSentTo(subject)).andExpect(status().isBadRequest());
    }

    @Test
    void sendsNoCodeWhenPhonesDiffer() throws Exception {
        String request = ApiClient.idOf(api.startLogin(phone));

        api.proveInBot(subject, "+998901112200", request);

        assertThat(bot.lastMessage(subject)).contains("mos emas");
    }

    @Test
    void sendsNoCodeForContactOfAnotherPerson() throws Exception {
        String request = ApiClient.idOf(api.startLogin(phone));
        BotUser user = new BotUser(subject, "Ali", Locale.of("ru"));
        conversation.started(user, UUID.fromString(request));

        conversation.contactShared(user, "boshqa-odam", phone);

        assertThat(bot.lastMessage(subject)).startsWith("Это не ваш номер");
        assertThat(bot.showsPhoneButton(subject)).isTrue();
    }

    @Test
    void directCodesAreLimitedButBotStillWorks() throws Exception {
        api.login(subject, phone);
        for (int sent = 0; sent < 10; sent++) {
            api.startLogin(phone).andExpect(jsonPath("$.codeSent").value(true));
        }

        api.startLogin(phone).andExpect(jsonPath("$.codeSent").value(false));

        api.confirmLogin(subject, phone).andExpect(status().isOk());
    }

    @Test
    void parallelStartsDoNotBypassTheLimit() throws Exception {
        api.login(subject, phone);
        Callable<Integer> start = () -> api.startLogin(phone).andReturn().getResponse().getStatus();

        try (var executor = Executors.newFixedThreadPool(8)) {
            executor.invokeAll(Stream.generate(() -> start).limit(16).toList());
        }

        assertThat(
                        jdbc.sql(
                                        "select count(*) from login_requests"
                                                + " where phone = ? and sent_directly")
                                .param(phone)
                                .query(Integer.class)
                                .single())
                .isEqualTo(10);
    }

    @Test
    void newOwnerOfPhoneGetsOwnAccount() throws Exception {
        api.login(subject, phone);
        String newOwner = UUID.randomUUID().toString();

        api.confirmLogin(newOwner, phone).andExpect(status().isOk());

        assertThat(
                        jdbc.sql("select count(*) from users where phone = ?")
                                .param(phone)
                                .query(Integer.class)
                                .single())
                .isEqualTo(2);
    }

    @Test
    void reportsBrokenBotAndBadPhone() throws Exception {
        api.startLogin("901234567").andExpect(status().isBadRequest());
        bot.breakDown();

        api.startLogin(phone)
                .andExpect(status().isServiceUnavailable())
                .andExpect(jsonPath("$.code").value("TELEGRAM_BOT_UNAVAILABLE"));
    }

    private String provenRequest() throws Exception {
        String request = ApiClient.idOf(api.startLogin(phone));
        api.proveInBot(subject, phone, request);
        return request;
    }

    private ResultActions enterCode(String request) throws Exception {
        return api.enterCode(request, bot.codeSentTo(subject));
    }

    private static void assertExpired(ResultActions result) throws Exception {
        result.andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("LOGIN_REQUEST_EXPIRED"));
    }
}
