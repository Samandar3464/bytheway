package uz.bytheway;

import static org.hamcrest.Matchers.contains;
import static org.hamcrest.Matchers.empty;
import static org.hamcrest.Matchers.everyItem;
import static org.hamcrest.Matchers.greaterThanOrEqualTo;
import static org.hamcrest.Matchers.hasItem;
import static org.hamcrest.Matchers.hasSize;
import static org.hamcrest.Matchers.is;
import static org.hamcrest.Matchers.not;
import static org.hamcrest.Matchers.nullValue;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.time.Clock;
import java.time.Instant;
import java.time.ZoneOffset;
import java.util.UUID;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.shared.RecentDays;

/** Administrator birovning safari, e'loni va kelishuvini ko'radi, oddiy foydalanuvchi ko'rmaydi. */
@IntegrationTest
class OversightApiTest {

    private static final String ADMIN = "/api/v1/admin/";

    @Autowired ApiClient api;
    @Autowired RideScenario rides;
    @Autowired JdbcClient jdbc;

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
    void findsTripsByDriverAndStatus() throws Exception {
        String another = rides.publish(api.loginApprovedDriver());

        see("trips?status=PLANNED")
                .andExpect(jsonPath("$.items[*].trip.id", contains(another, trip)))
                .andExpect(jsonPath("$.items[1].driver.id").value(idOf(driver)))
                .andExpect(jsonPath("$.items[1].vehicle.plate").value("01A123BC"));
        see("trips?status=&driverId=" + idOf(driver))
                .andExpect(jsonPath("$.items[*].trip.id", contains(trip)));
        see("trips?status=ACTIVE").andExpect(jsonPath("$.items", empty()));
    }

    @Test
    void findsRideRequestsByPassengerAndStatus() throws Exception {
        String request = rides.request(passenger);

        see("ride-requests?status=OPEN")
                .andExpect(jsonPath("$.items[*].request.id", contains(request)))
                .andExpect(jsonPath("$.items[0].passenger.id").value(idOf(passenger)));
        see("ride-requests?status=CANCELLED")
                .andExpect(jsonPath("$.items[*].request.status", everyItem(is("CANCELLED"))))
                .andExpect(jsonPath("$.items[*].request.id", not(hasItem(request))));
        see("ride-requests?passengerId=" + idOf(driver)).andExpect(jsonPath("$.items", empty()));
    }

    @Test
    void showsAgreementToBothSidesWithItsPriceHistory() throws Exception {
        String booking = rides.agree(driver, trip, passenger);

        for (Session side : new Session[] {driver, passenger}) {
            see("bookings?userId=" + idOf(side))
                    .andExpect(jsonPath("$.items[*].id", contains(booking)));
        }
        see("bookings?status=CANCELLED&tripId=" + trip).andExpect(jsonPath("$.items", empty()));
        see("bookings/" + booking)
                .andExpect(jsonPath("$.driver.id").value(idOf(driver)))
                .andExpect(jsonPath("$.passenger.id").value(idOf(passenger)));
        see("offers?tripId=" + trip)
                .andExpect(jsonPath("$.items[*].status", contains("ACCEPTED")))
                .andExpect(jsonPath("$.items[0].proposedBy").value("PASSENGER"))
                .andExpect(jsonPath("$.items[0].pricePerPerson").value(15000));
    }

    @Test
    void gathersEverythingAboutOneUser() throws Exception {
        String user = "users/" + idOf(driver);
        String booking = rides.agree(driver, trip, passenger);
        String bookingPath = "/api/v1/bookings/" + booking;
        see(user + "/rating").andExpect(jsonPath("$.rating", nullValue()));
        api.post(driver, "/api/v1/trips/" + trip + "/start", "").andExpect(status().isOk());
        api.post(driver, bookingPath + "/pickup", "").andExpect(status().isNoContent());
        api.post(driver, bookingPath + "/dropoff", "").andExpect(status().isNoContent());
        api.post(passenger, bookingPath + "/rating", "{\"score\":2,\"comment\":\"Kech qoldi\"}")
                .andExpect(status().isNoContent());
        api.post(passenger, bookingPath + "/complaint", "{\"reason\":\"UNSAFE_DRIVING\"}")
                .andExpect(status().isNoContent());

        see(user).andExpect(jsonPath("$.phone").isNotEmpty());
        see(user + "/driver-verification")
                .andExpect(jsonPath("$.application.verification.status").value("APPROVED"));
        see(user + "/rating").andExpect(jsonPath("$.rating.average").value(2.0));
        see(user + "/ratings")
                .andExpect(jsonPath("$.total").value(1))
                .andExpect(jsonPath("$.items[0].comment").value("Kech qoldi"))
                .andExpect(jsonPath("$.items[0].author.id").value(idOf(passenger)));
        see(user + "/complaints").andExpect(jsonPath("$.items[*].bookingId", contains(booking)));
        see("users/" + idOf(passenger) + "/complaints").andExpect(jsonPath("$.items", empty()));
        see("users/" + idOf(passenger) + "/driver-verification")
                .andExpect(jsonPath("$.application", nullValue()));
    }

    @Test
    void countsRecordsByTashkentDay() throws Exception {
        String lateTrip = rides.publish(api.loginApprovedDriver());
        rides.agree(driver, trip, passenger);
        Instant midnight = RecentDays.last(3, Clock.systemUTC()).start();
        moveCreation(trip, midnight);
        moveCreation(lateTrip, midnight.minusSeconds(1));

        see("trips/daily?days=7")
                .andExpect(jsonPath("$.days", hasSize(7)))
                .andExpect(jsonPath("$.days[3].count").value(1))
                .andExpect(jsonPath("$.days[4].count").value(1))
                .andExpect(jsonPath("$.days[5].count").value(0));
        for (String list : new String[] {"ride-requests", "bookings"}) {
            see(list + "/daily?days=30")
                    .andExpect(jsonPath("$.days", hasSize(30)))
                    .andExpect(jsonPath("$.days[29].count", greaterThanOrEqualTo(1)));
        }
        api.get(admin, ADMIN + "trips/daily?days=31").andExpect(status().isBadRequest());
    }

    @ParameterizedTest
    @ValueSource(strings = {"trips", "ride-requests", "bookings", "offers", "trips/daily?days=7"})
    void hidesOversightFromOrdinaryUsers(String list) throws Exception {
        api.get(driver, ADMIN + list).andExpect(status().isForbidden());
    }

    @Test
    void reportsUnknownUserAndBooking() throws Exception {
        api.get(admin, ADMIN + "users/" + trip).andExpect(status().isNotFound());
        api.get(admin, ADMIN + "bookings/" + trip).andExpect(status().isNotFound());
    }

    private ResultActions see(String path) throws Exception {
        return api.get(admin, ADMIN + path).andExpect(status().isOk());
    }

    private void moveCreation(String tripId, Instant createdAt) {
        jdbc.sql("update trips set created_at = ? where id = ?")
                .param(createdAt.atOffset(ZoneOffset.UTC))
                .param(UUID.fromString(tripId))
                .update();
    }

    private String idOf(Session session) throws Exception {
        return ApiClient.idOf(api.get(session, "/api/v1/me"));
    }
}
