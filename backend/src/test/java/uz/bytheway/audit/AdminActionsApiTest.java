package uz.bytheway.audit;

import static org.assertj.core.api.Assertions.assertThat;
import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;
import uz.bytheway.RideScenario;

/** Administratorning aralashuvi (F26): amal bajariladi va jurnalda sababi bilan qoladi. */
@IntegrationTest
class AdminActionsApiTest {

    private static final String ADMIN = "/api/v1/admin/";
    private static final String REASON = "{\"reason\":\" Shubhali e'lon \"}";

    @Autowired ApiClient api;
    @Autowired RideScenario rides;

    private Session admin;
    private Session driver;
    private Session passenger;
    private String trip;

    @BeforeEach
    void prepare() throws Exception {
        rides.closeEverything();
        admin = api.loginAdmin();
        driver = api.loginApprovedDriver();
        passenger = api.loginNewUser();
        trip = rides.publish(driver);
    }

    @Test
    void cancelsTripWithItsAgreements() throws Exception {
        String booking = rides.agree(driver, trip, passenger);

        act("trips/" + trip + "/cancel").andExpect(jsonPath("$.status").value("CANCELLED"));

        assertThat(rides.statusOf("bookings", booking)).isEqualTo("CANCELLED");
        see("trips/" + trip).andExpect(jsonPath("$.trip.status").value("CANCELLED"));
        journalOf(driver)
                .andExpect(jsonPath("$.items[0].action").value("TRIP_CANCELLED"))
                .andExpect(jsonPath("$.items[0].targetId").value(trip))
                .andExpect(jsonPath("$.items[0].admin.id").value(idOf(admin)))
                .andExpect(jsonPath("$.items[0].person.id").value(idOf(driver)))
                .andExpect(jsonPath("$.items[0].reason").value("Shubhali e'lon"));
    }

    @Test
    void refusedActionLeavesNoTrace() throws Exception {
        String booking = rides.agree(driver, trip, passenger);
        api.post(driver, "/api/v1/trips/" + trip + "/start", "").andExpect(status().isOk());
        api.post(driver, "/api/v1/bookings/" + booking + "/pickup", "")
                .andExpect(status().isNoContent());

        api.post(admin, ADMIN + "trips/" + trip + "/cancel", REASON)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("PASSENGER_ON_BOARD"));
        api.post(admin, ADMIN + "bookings/" + booking + "/cancel", REASON)
                .andExpect(status().isConflict());

        assertThat(rides.statusOf("trips", trip)).isEqualTo("ACTIVE");
        journalOf(driver).andExpect(jsonPath("$.items[*].action", contains("DRIVER_APPROVED")));
        see("actions?action=BOOKING_CANCELLED&size=100")
                .andExpect(jsonPath("$.items[?(@.targetId == '" + booking + "')]", empty()));
    }

    @Test
    void cancelsOneAgreementAndKeepsTheTrip() throws Exception {
        String booking = rides.agree(driver, trip, passenger);

        api.post(admin, ADMIN + "bookings/" + booking + "/cancel", REASON)
                .andExpect(status().isNoContent());

        assertThat(rides.statusOf("bookings", booking)).isEqualTo("CANCELLED");
        assertThat(rides.statusOf("trips", trip)).isEqualTo("PLANNED");
        api.get(passenger, "/api/v1/ride-requests")
                .andExpect(jsonPath("$.items[0].status").value("MATCHED"));
        see("actions?action=BOOKING_CANCELLED")
                .andExpect(jsonPath("$.items[0].targetId").value(booking))
                .andExpect(jsonPath("$.items[0].person", nullValue()));
    }

    @Test
    void closesRideRequest() throws Exception {
        String request = rides.request(passenger);

        act("ride-requests/" + request + "/cancel");

        see("ride-requests/" + request)
                .andExpect(jsonPath("$.request.status").value("CANCELLED"))
                .andExpect(jsonPath("$.passenger.id").value(idOf(passenger)));
        journalOf(passenger)
                .andExpect(jsonPath("$.items[*].action", contains("RIDE_REQUEST_CANCELLED")));
    }

    @Test
    void revokedDriverLosesTripsAndMayApplyAgain() throws Exception {
        String onBoard = rides.agree(driver, trip, passenger);
        api.post(driver, "/api/v1/trips/" + trip + "/start", "").andExpect(status().isOk());
        api.post(driver, "/api/v1/bookings/" + onBoard + "/pickup", "")
                .andExpect(status().isNoContent());
        String revoke = "driver-verifications/" + verificationOf(driver) + "/revoke";

        act(revoke)
                .andExpect(jsonPath("$.status").value("REJECTED"))
                .andExpect(jsonPath("$.rejectionReason").value("Shubhali e'lon"));

        assertThat(rides.statusOf("trips", trip)).isEqualTo("CANCELLED");
        assertThat(rides.statusOf("bookings", onBoard)).isEqualTo("COMPLETED");
        api.post(admin, ADMIN + revoke, REASON)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("DRIVER_NOT_APPROVED"));
        journalOf(driver)
                .andExpect(
                        jsonPath(
                                "$.items[*].action",
                                contains("DRIVER_REVOKED", "DRIVER_APPROVED")));
        api.reviewDriver(api.applyAsDriver(driver), "approve", "{}").andExpect(status().isOk());
        rides.publish(driver);
    }

    @Test
    void removesProfilePhoto() throws Exception {
        api.uploadPhoto(passenger);
        String remove = "users/" + idOf(passenger) + "/remove-photo";

        act(remove).andExpect(jsonPath("$.photoId", nullValue()));

        api.post(admin, ADMIN + remove, REASON).andExpect(status().isNotFound());
        journalOf(passenger).andExpect(jsonPath("$.items[*].action", contains("PHOTO_REMOVED")));
    }

    @Test
    void recordsBlockingOnceAndUnblocking() throws Exception {
        String user = "users/" + idOf(passenger);

        act(user + "/block");
        act(user + "/unblock");
        act(user + "/unblock");

        journalOf(passenger)
                .andExpect(
                        jsonPath("$.items[*].action", contains("USER_UNBLOCKED", "USER_BLOCKED")));
    }

    @Test
    void recordsResolvedComplaintAndShowsLowRatings() throws Exception {
        String booking = rides.agree(driver, trip, passenger);
        String path = "/api/v1/bookings/" + booking;
        api.post(driver, "/api/v1/trips/" + trip + "/start", "").andExpect(status().isOk());
        api.post(driver, path + "/pickup", "").andExpect(status().isNoContent());
        api.post(driver, path + "/dropoff", "").andExpect(status().isNoContent());
        api.post(passenger, path + "/rating", "{\"score\":2}").andExpect(status().isNoContent());
        api.post(driver, path + "/rating", "{\"score\":3}").andExpect(status().isNoContent());
        api.post(passenger, path + "/complaint", "{\"reason\":\"UNSAFE_DRIVING\"}")
                .andExpect(status().isNoContent());
        String complaint =
                JsonPath.read(body(see("users/" + idOf(driver) + "/complaints")), "$.items[0].id");

        api.post(
                        admin,
                        ADMIN + "complaints/" + complaint + "/resolve",
                        "{\"resolution\":\"Ogohlantirildi\"}")
                .andExpect(status().isNoContent());

        journalOf(driver)
                .andExpect(jsonPath("$.items[0].action").value("COMPLAINT_RESOLVED"))
                .andExpect(jsonPath("$.items[0].reason").value("Ogohlantirildi"));
        see("ratings?maxScore=2")
                .andExpect(jsonPath("$.items[0].bookingId").value(booking))
                .andExpect(jsonPath("$.items[0].rated.id").value(idOf(driver)))
                .andExpect(jsonPath("$.items[?(@.score > 2)]", empty()));
        see("ratings").andExpect(jsonPath("$.items[*].score", hasItem(3)));
        api.get(admin, ADMIN + "ratings?maxScore=6").andExpect(status().isBadRequest());
    }

    @ParameterizedTest
    @ValueSource(strings = {"trips", "bookings", "ride-requests"})
    void requiresReasonAndExistingTarget(String kind) throws Exception {
        String path = ADMIN + kind + "/" + idOf(driver) + "/cancel";
        api.post(admin, path, "{\"reason\":\" \"}").andExpect(status().isBadRequest());
        api.post(admin, path, REASON).andExpect(status().isNotFound());
        api.post(driver, path, REASON).andExpect(status().isForbidden());
    }

    @Test
    void hidesJournalFromOrdinaryUsers() throws Exception {
        api.get(driver, ADMIN + "actions").andExpect(status().isForbidden());
    }

    private ResultActions act(String path) throws Exception {
        return api.post(admin, ADMIN + path, REASON).andExpect(status().isOk());
    }

    private ResultActions see(String path) throws Exception {
        return api.get(admin, ADMIN + path).andExpect(status().isOk());
    }

    private ResultActions journalOf(Session person) throws Exception {
        return see("actions?personId=" + idOf(person));
    }

    private String verificationOf(Session person) throws Exception {
        return ApiClient.idOf(api.get(person, "/api/v1/driver/verification"));
    }

    private String idOf(Session session) throws Exception {
        return ApiClient.idOf(api.get(session, "/api/v1/me"));
    }

    private static String body(ResultActions result) throws Exception {
        return result.andReturn().getResponse().getContentAsString();
    }
}
