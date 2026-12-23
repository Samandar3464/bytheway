package uz.bytheway.identity;

import static org.assertj.core.api.Assertions.assertThat;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.awt.Color;
import java.awt.image.BufferedImage;
import java.io.ByteArrayInputStream;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.HexFormat;
import java.util.UUID;
import java.util.concurrent.Callable;
import java.util.concurrent.Executors;
import java.util.stream.IntStream;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpHeaders;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.jdbc.core.simple.JdbcClient;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import uz.bytheway.ApiClient;
import uz.bytheway.ApiClient.Session;
import uz.bytheway.IntegrationTest;

@IntegrationTest
class ProfilePhotoApiTest {

    private static final String ME = "/api/v1/me";
    private static final String MY_PHOTO = ME + "/photo";
    private static final String PHOTOS = "/api/v1/photos/";

    /** EXIF bo'lagi: telefon yon tomonga tutilgan, rasmni o'ngga 90 gradus burish kerak. */
    private static final byte[] TURNED_SIDEWAYS =
            HexFormat.of()
                    .parseHex(
                            "ffe10022457869660000"
                                    + "4d4d002a00000008"
                                    + "0001011200030000000100060000"
                                    + "00000000");

    @Autowired MockMvc mvc;
    @Autowired ApiClient api;
    @Autowired JdbcClient jdbc;

    private Session user;

    @BeforeEach
    void login() throws Exception {
        user = api.loginNewUser();
    }

    @Test
    void otherPeopleSeeUploadedPhotoAsSmallSquare() throws Exception {
        String photoId = photoIdOf(upload(jpeg(900, 600)).andExpect(status().isOk()));

        api.get(user, ME).andExpect(jsonPath("$.photoId").value(photoId));
        byte[] shown =
                api.get(api.loginNewUser(), PHOTOS + photoId)
                        .andExpect(status().isOk())
                        .andExpect(content().contentType(MediaType.IMAGE_JPEG))
                        .andExpect(
                                header().string(
                                                HttpHeaders.CACHE_CONTROL,
                                                "max-age=2592000, private"))
                        .andReturn()
                        .getResponse()
                        .getContentAsByteArray();
        BufferedImage image = read(shown);
        assertThat(image.getWidth()).isEqualTo(512);
        assertThat(image.getHeight()).isEqualTo(512);
    }

    @Test
    void turnsPhotoUprightAndDropsHiddenDetails() throws Exception {
        String photoId = photoIdOf(upload(sidewaysJpeg()).andExpect(status().isOk()));

        byte[] shown =
                api.get(user, PHOTOS + photoId).andReturn().getResponse().getContentAsByteArray();

        assertThat(new String(shown, StandardCharsets.ISO_8859_1)).doesNotContain("Exif");
        // Asl rasmning chap yarmi qizil edi, burilgandan keyin u yuqorida turadi
        BufferedImage image = read(shown);
        assertThat(new Color(image.getRGB(256, 60)).getRed()).isGreaterThan(200);
        assertThat(new Color(image.getRGB(256, 450)).getRed()).isLessThan(60);
    }

    @Test
    void newPhotoReplacesOldOne() throws Exception {
        String first = photoIdOf(upload(jpeg(600, 600)));
        String second = photoIdOf(upload(jpeg(600, 600)));

        api.get(user, PHOTOS + first)
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("PHOTO_NOT_FOUND"));
        api.get(user, PHOTOS + second).andExpect(status().isOk());
    }

    @Test
    void removesPhoto() throws Exception {
        String photoId = photoIdOf(upload(jpeg(600, 600)));

        remove().andExpect(status().isOk()).andExpect(jsonPath("$.photoId").isEmpty());

        api.get(user, PHOTOS + photoId).andExpect(status().isNotFound());
        remove().andExpect(status().isOk());
    }

    @Test
    void parallelUploadsLeaveNoOrphans() throws Exception {
        byte[] photo = jpeg(600, 600);
        long before = countPhotos();
        try (var pool = Executors.newFixedThreadPool(4)) {
            Callable<Integer> upload = () -> upload(photo).andReturn().getResponse().getStatus();
            for (var result :
                    pool.invokeAll(IntStream.range(0, 4).mapToObj(i -> upload).toList())) {
                assertThat(result.get()).isEqualTo(200);
            }
        }

        assertThat(countPhotos()).isEqualTo(before + 1);
    }

    @Test
    void rejectsFileThatIsNotAPhoto() throws Exception {
        assertUnsupported("<script>".getBytes(StandardCharsets.UTF_8));
        assertUnsupported(HexFormat.of().parseHex("ffd8ffe000104a46494600"));
    }

    @Test
    void rejectsPhotoThatWouldFillMemory() throws Exception {
        upload(png(5000, 4000))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("PHOTO_TOO_LARGE"));
    }

    @Test
    void requiresLoginAndExistingPhoto() throws Exception {
        String photoId = photoIdOf(upload(jpeg(600, 600)));

        mvc.perform(get(PHOTOS + photoId)).andExpect(status().isUnauthorized());
        api.get(user, PHOTOS + UUID.randomUUID()).andExpect(status().isNotFound());
    }

    private void assertUnsupported(byte[] file) throws Exception {
        upload(file)
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("PHOTO_FORMAT_UNSUPPORTED"));
    }

    private ResultActions upload(byte[] file) throws Exception {
        return mvc.perform(
                multipart(HttpMethod.PUT, MY_PHOTO)
                        .file(new MockMultipartFile("photo", file))
                        .header(HttpHeaders.AUTHORIZATION, user.authorization()));
    }

    private ResultActions remove() throws Exception {
        return mvc.perform(
                delete(MY_PHOTO).header(HttpHeaders.AUTHORIZATION, user.authorization()));
    }

    private long countPhotos() {
        return jdbc.sql("select count(*) from photos").query(Long.class).single();
    }

    private static String photoIdOf(ResultActions result) throws Exception {
        return JsonPath.read(result.andReturn().getResponse().getContentAsString(), "$.photoId");
    }

    private static BufferedImage read(byte[] file) throws IOException {
        return ImageIO.read(new ByteArrayInputStream(file));
    }

    private static byte[] sidewaysJpeg() throws IOException {
        byte[] plain = jpeg(800, 600);
        ByteArrayOutputStream file = new ByteArrayOutputStream();
        file.write(plain, 0, 2);
        file.write(TURNED_SIDEWAYS);
        file.write(plain, 2, plain.length - 2);
        return file.toByteArray();
    }

    /** Chap yarmi qizil, o'ng yarmi qora. */
    private static byte[] jpeg(int width, int height) throws IOException {
        return encode(width, height, "jpg");
    }

    private static byte[] png(int width, int height) throws IOException {
        return encode(width, height, "png");
    }

    private static byte[] encode(int width, int height, String format) throws IOException {
        BufferedImage image = new BufferedImage(width, height, BufferedImage.TYPE_INT_RGB);
        var graphics = image.createGraphics();
        graphics.setColor(Color.RED);
        graphics.fillRect(0, 0, width / 2, height);
        graphics.dispose();
        ByteArrayOutputStream file = new ByteArrayOutputStream();
        ImageIO.write(image, format, file);
        return file.toByteArray();
    }
}
