package uz.bytheway.identity;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.not;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;
import uz.bytheway.identity.application.AdministratorService;

@IntegrationTest
class AdministratorApiTest {

    private static final String ADMIN = "/api/v1/admin/";
    private static final String REASON = "{\"reason\":\"Yangi xodim\"}";

    @Autowired ApiClient api;
    @Autowired AdministratorService administrators;
    @Autowired JdbcClient jdbc;

    private Session chief;
    private Session person;

    @BeforeEach
    void prepare() throws Exception {
        chief = api.loginAdmin();
        person = api.loginNewUser();
    }

    @Test
    void moderatorWorksAtOnceButCannotTouchSettingsOrAdministrators() throws Exception {
        api.get(person, ADMIN + "complaints").andExpect(status().isForbidden());

        change(person, "appoint").andExpect(jsonPath("$.role").value("MODERATOR"));

        api.get(person, ADMIN + "complaints").andExpect(status().isOk());
        api.get(person, ADMIN + "settings").andExpect(status().isForbidden());
        api.get(person, ADMIN + "administrators").andExpect(status().isForbidden());
        api.post(person, path(api.loginNewUser(), "appoint"), REASON)
                .andExpect(status().isForbidden());
        api.post(person, ADMIN + "settings/TIME_WINDOW_MINUTES/change", "{}")
                .andExpect(status().isForbidden());
        api.get(chief, ADMIN + "administrators?size=100")
                .andExpect(jsonPath("$.items[*].id", hasItem(idOf(person))))
                .andExpect(jsonPath("$.items[*].id", hasItem(idOf(chief))));
    }

    @Test
    void dismissedModeratorIsStoppedAtOnce() throws Exception {
        change(person, "appoint").andExpect(status().isOk());

        change(person, "dismiss").andExpect(jsonPath("$.role").value("USER"));

        api.get(person, ADMIN + "complaints").andExpect(status().isForbidden());
        api.get(chief, ADMIN + "administrators?size=100")
                .andExpect(jsonPath("$.items[*].id", not(hasItem(idOf(person)))));
        api.get(chief, ADMIN + "actions?personId=" + idOf(person))
                .andExpect(
                        jsonPath(
                                "$.items[*].action",
                                contains("MODERATOR_DISMISSED", "MODERATOR_APPOINTED")));
    }

    @Test
    void refusesRepeatedAppointmentAndDismissingChief() throws Exception {
        change(person, "appoint").andExpect(status().isOk());

        change(person, "appoint")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("ALREADY_ADMINISTRATOR"));
        change(chief, "dismiss")
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("NOT_MODERATOR"));
        api.post(chief, ADMIN + "users/" + idOf(person) + "/block", REASON)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("ADMIN_CANNOT_BE_BLOCKED"));
    }

    @Test
    void refusesBlockedUser() throws Exception {
        String id = idOf(person);
        api.post(chief, ADMIN + "users/" + id + "/block", REASON).andExpect(status().isOk());

        api.post(chief, ADMIN + "administrators/" + id + "/appoint", REASON)
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("USER_BLOCKED"));
    }

    @Test
    void administratorRemovedFromListLosesAccessOnRestart() throws Exception {
        makeAdmin(idOf(person));
        api.get(person, ADMIN + "settings").andExpect(status().isOk());

        administrators.revokeUnlisted();

        api.get(person, ADMIN + "users").andExpect(status().isForbidden());
        api.get(chief, ADMIN + "settings").andExpect(status().isOk());
    }

    @Test
    void administratorRemovedFromListLosesAccessOnLogin() throws Exception {
        String subject = UUID.randomUUID().toString();
        makeAdmin(idOf(api.login(subject, "+998901112233")));

        Session again = api.login(subject, "+998901112233");

        api.get(again, ADMIN + "users").andExpect(status().isForbidden());
    }

    @Test
    void moderatorKeepsRoleOnLoginAndRestart() throws Exception {
        String subject = UUID.randomUUID().toString();
        change(api.login(subject, "+998901112233"), "appoint").andExpect(status().isOk());

        administrators.revokeUnlisted();

        api.get(api.login(subject, "+998901112233"), ADMIN + "users").andExpect(status().isOk());
    }

    @ParameterizedTest
    @ValueSource(strings = {"ACTIVE", "BLOCKED"})
    void filtersUsersByStatus(String status) throws Exception {
        String blocked = idOf(person);
        api.post(chief, ADMIN + "users/" + blocked + "/block", REASON).andExpect(status().isOk());

        api.get(chief, ADMIN + "users?size=100&status=" + status)
                .andExpect(
                        jsonPath(
                                "$.items[*].id",
                                status.equals("BLOCKED")
                                        ? hasItem(blocked)
                                        : not(hasItem(blocked))));
    }

    private ResultActions change(Session target, String action) throws Exception {
        return api.post(chief, path(target, action), REASON);
    }

    private String path(Session target, String action) throws Exception {
        return ADMIN + "administrators/" + idOf(target) + "/" + action;
    }

    private void makeAdmin(String id) {
        jdbc.sql("update users set role = 'ADMIN' where id = ?")
                .param(UUID.fromString(id))
                .update();
    }

    private String idOf(Session session) throws Exception {
        return ApiClient.idOf(api.get(session, "/api/v1/me"));
    }
}
