package uz.bytheway.driver;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.HexFormat;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.IntegrationTest;

@IntegrationTest
class DriverVerificationApiTest {

    private static final String LIST = "/api/v1/admin/driver-verifications";
    private static final String REVIEW = LIST + "/";
    private static final byte[] JPEG = HexFormat.of().parseHex("ffd8ffe000104a46494600");
    private static final byte[] PNG = HexFormat.of().parseHex("89504e470d0a1a0a0000000d");

    @Autowired MockMvc mvc;
    @Autowired ApiClient api;

    @Value("${app.driver.documents-dir}")
    Path documentsDir;

    private String driver;
    private String admin;

    @BeforeEach
    void login() throws Exception {
        driver = api.loginNewUser().authorization();
        admin = api.loginAdmin().authorization();
    }

    @Test
    void adminSeesAndApprovesSubmittedDriver() throws Exception {
        String id = idOf(submit(JPEG).andExpect(status().isCreated()));

        mvc.perform(get(LIST + "?size=100").header(HttpHeaders.AUTHORIZATION, admin))
                .andExpect(status().isOk())
                .andExpect(
                        jsonPath("$.items[?(@.verification.id == '%s')].driver.phone", id)
                                .value("+998901112233"));
        mvc.perform(
                        get(REVIEW + id + "/documents/DRIVER_LICENSE")
                                .header(HttpHeaders.AUTHORIZATION, admin))
                .andExpect(content().contentType(MediaType.IMAGE_JPEG))
                .andExpect(content().bytes(JPEG));
        approve(id).andExpect(status().isOk());

        myVerification()
                .andExpect(jsonPath("$.status").value("APPROVED"))
                .andExpect(jsonPath("$.vehicle.plate").value("01A123BC"));
        approve(id)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("VERIFICATION_ALREADY_REVIEWED"));
        submit(JPEG)
                .andExpect(status().isConflict())
                .andExpect(jsonPath("$.code").value("VERIFICATION_ALREADY_SUBMITTED"));
    }

    @Test
    void rejectedDriverCanResubmitAndOldFilesAreDeleted() throws Exception {
        String id = idOf(submit(JPEG).andExpect(status().isCreated()));
        long filesAfterFirstSubmit = countFiles();
        mvc.perform(
                        post(REVIEW + id + "/reject")
                                .header(HttpHeaders.AUTHORIZATION, admin)
                                .contentType(MediaType.APPLICATION_JSON)
                                .content("{\"reason\":\"Rasm xira\"}"))
                .andExpect(status().isOk());
        myVerification().andExpect(jsonPath("$.rejectionReason").value("Rasm xira"));

        submit(PNG).andExpect(status().isCreated());

        myVerification()
                .andExpect(jsonPath("$.status").value("PENDING"))
                .andExpect(jsonPath("$.rejectionReason").doesNotExist());
        assertThat(countFiles()).isEqualTo(filesAfterFirstSubmit);
    }

    @Test
    void rejectsFileThatIsNotAnImage() throws Exception {
        submit("<script>".getBytes(java.nio.charset.StandardCharsets.UTF_8))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("DOCUMENT_FORMAT_UNSUPPORTED"));
    }

    @Test
    void reportsMissingFields() throws Exception {
        mvc.perform(
                        multipart("/api/v1/driver/verification")
                                .file(new MockMultipartFile("driverLicense", JPEG))
                                .header(HttpHeaders.AUTHORIZATION, driver))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.fields.vehicleRegistration").exists())
                .andExpect(jsonPath("$.fields.plate").exists());
    }

    @Test
    void ordinaryUserCannotReview() throws Exception {
        String id = idOf(submit(JPEG).andExpect(status().isCreated()));

        mvc.perform(post(REVIEW + id + "/approve").header(HttpHeaders.AUTHORIZATION, driver))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.code").value("ACCESS_DENIED"));
    }

    @Test
    void validatesPageSize() throws Exception {
        mvc.perform(get(LIST + "?size=1000").header(HttpHeaders.AUTHORIZATION, admin))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("INVALID_REQUEST"));
    }

    private ResultActions submit(byte[] image) throws Exception {
        return mvc.perform(
                multipart("/api/v1/driver/verification")
                        .file(new MockMultipartFile("driverLicense", image))
                        .file(new MockMultipartFile("vehicleRegistration", image))
                        .param("model", "Cobalt")
                        .param("plate", "01 a 123 bc")
                        .param("color", "Oq")
                        .param("seats", "4")
                        .header(HttpHeaders.AUTHORIZATION, driver));
    }

    private ResultActions approve(String id) throws Exception {
        return mvc.perform(post(REVIEW + id + "/approve").header(HttpHeaders.AUTHORIZATION, admin));
    }

    private ResultActions myVerification() throws Exception {
        return mvc.perform(
                        get("/api/v1/driver/verification")
                                .header(HttpHeaders.AUTHORIZATION, driver))
                .andExpect(status().isOk());
    }

    private long countFiles() throws Exception {
        try (var files = Files.list(documentsDir)) {
            return files.count();
        }
    }

    private static String idOf(ResultActions result) throws Exception {
        return JsonPath.read(result.andReturn().getResponse().getContentAsString(), "$.id");
    }
}
