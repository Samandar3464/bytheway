package uz.bytheway.identity;

import static org.hamcrest.Matchers.containsString;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.forwardedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.redirectedUrl;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.test.web.servlet.MockMvc;
import uz.bytheway.IntegrationTest;

@IntegrationTest
class AdminPanelTest {

    @Autowired MockMvc mvc;

    @Test
    void servesPageThatRunsOnlyKnownScripts() throws Exception {
        mvc.perform(get("/admin")).andExpect(redirectedUrl("/admin/"));
        mvc.perform(get("/admin/")).andExpect(forwardedUrl("/admin/index.html"));
        mvc.perform(get("/admin/index.html"))
                .andExpect(status().isOk())
                .andExpect(content().string(containsString("ByTheWay admin")))
                .andExpect(
                        header().string(
                                        "Content-Security-Policy",
                                        containsString(
                                                "script-src 'self' https://oauth.telegram.org;")));
    }

    @Test
    void pageIsOpenButItsDataIsNot() throws Exception {
        mvc.perform(get("/admin/main.js")).andExpect(status().isOk());
        mvc.perform(get("/api/v1/auth/telegram")).andExpect(jsonPath("$.clientId").isNotEmpty());
        mvc.perform(get("/api/v1/admin/users")).andExpect(status().isUnauthorized());
    }
}
