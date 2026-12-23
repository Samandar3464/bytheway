package uz.bytheway.identity.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Size;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.identity.application.AuthProperties;
import uz.bytheway.identity.application.LoginService;
import uz.bytheway.identity.application.SessionService;
import uz.bytheway.identity.application.TokenPair;

@RestController
@RequestMapping("/api/v1/auth")
class AuthController {

    private final LoginService loginService;
    private final SessionService sessionService;
    private final AuthProperties properties;

    AuthController(
            LoginService loginService, SessionService sessionService, AuthProperties properties) {
        this.loginService = loginService;
        this.sessionService = sessionService;
        this.properties = properties;
    }

    /** Veb-sahifadagi Telegram tugmasi uchun. Client ID maxfiy emas. */
    @GetMapping("/telegram")
    TelegramClient telegramClient() {
        return new TelegramClient(properties.telegramClientId());
    }

    @PostMapping("/telegram")
    TokenPair login(@Valid @RequestBody TelegramLoginRequest request) {
        return loginService.login(request.idToken());
    }

    @PostMapping("/refresh")
    TokenPair refresh(@Valid @RequestBody RefreshRequest request) {
        return sessionService.refresh(request.refreshToken());
    }

    @PostMapping("/logout")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    void logout(@Valid @RequestBody RefreshRequest request) {
        sessionService.close(request.refreshToken());
    }

    record TelegramClient(String clientId) {}

    record TelegramLoginRequest(@NotBlank @Size(max = 8192) String idToken) {}

    record RefreshRequest(@NotBlank @Size(max = 200) String refreshToken) {}
}
