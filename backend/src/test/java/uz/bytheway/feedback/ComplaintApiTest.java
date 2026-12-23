package uz.bytheway.feedback;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;
import uz.bytheway.RideScenario;

@IntegrationTest
class ComplaintApiTest {

    private static final String ADMIN_PATH = "/api/v1/admin/complaints";

    @Autowired ApiClient api;
    @Autowired JdbcClient jdbc;
    @Autowired RideScenario rides;

    private Session passenger;
    private String booking;

    @BeforeEach
    void prepare() throws Exception {
        jdbc.sql("delete from complaints").update();
        rides.closeEverything();
        Session driver = api.loginApprovedDriver();
        passenger = api.loginNewUser();
        booking = rides.agree(driver, rides.publish(driver), passenger);
    }

    @Test
    void adminSeesAndResolvesComplaint() throws Exception {
        Session admin = api.loginAdmin();
        complain(passenger, "{\"reason\":\"PRICE_CHANGED\",\"comment\":\" 20 ming so'radi \"}")
                .andExpect(status().isNoContent());

        ResultActions open =
                api.get(admin, ADMIN_PATH)
                        .andExpect(jsonPath("$.items[*].bookingId", contains(booking)))
                        .andExpect(jsonPath("$.items[0].reason").value("PRICE_CHANGED"))
                        .andExpect(jsonPath("$.items[0].comment").value("20 ming so'radi"))
                        .andExpect(jsonPath("$.items[0].accused.phone").isNotEmpty());
        String id =
                JsonPath.read(open.andReturn().getResponse().getContentAsString(), "$.items[0].id");
        resolve(admin, id).andExpect(status().isNoContent());

        api.get(admin, ADMIN_PATH).andExpect(jsonPath("$.items", empty()));
        api.get(admin, ADMIN_PATH + "?status=RESOLVED")
                .andExpect(jsonPath("$.items[0].resolution").value("Ogohlantirildi"));
        resolve(admin, id)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("COMPLAINT_RESOLVED"));
    }

    @Test
    void onlyParticipantComplainsAndOnlyOnce() throws Exception {
        String body = "{\"reason\":\"NO_SHOW\"}";

        complain(api.loginNewUser(), body).andExpect(status().isNotFound());
        complain(passenger, body).andExpect(status().isNoContent());
        complain(passenger, body)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("ALREADY_COMPLAINED"));
    }

    @Test
    void otherReasonNeedsExplanation() throws Exception {
        complain(passenger, "{\"reason\":\"OTHER\",\"comment\":\" \"}")
                .andExpect(jsonPath("$.code").value("COMPLAINT_COMMENT_REQUIRED"));
        complain(passenger, "{}").andExpect(status().isBadRequest());
    }

    @Test
    void userCannotReadComplaints() throws Exception {
        api.get(passenger, ADMIN_PATH).andExpect(status().isForbidden());
    }

    private ResultActions complain(Session author, String body) throws Exception {
        return api.post(author, "/api/v1/bookings/" + booking + "/complaint", body);
    }

    private ResultActions resolve(Session admin, String id) throws Exception {
        return api.post(
                admin, ADMIN_PATH + "/" + id + "/resolve", "{\"resolution\":\"Ogohlantirildi\"}");
    }
}
