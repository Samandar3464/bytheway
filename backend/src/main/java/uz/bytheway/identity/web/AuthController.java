package uz.bytheway.identity.web;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;
import jakarta.validation.constraints.Size;
import java.util.Optional;
import java.util.UUID;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import uz.bytheway.identity.application.LoginService;
import uz.bytheway.identity.application.SessionService;
import uz.bytheway.identity.application.StartedLogin;
import uz.bytheway.identity.application.TokenPair;
import uz.bytheway.identity.domain.Language;
import uz.bytheway.shared.web.RequestLimit;

@RestController
@RequestMapping("/api/v1/auth")
class AuthController {

    private final LoginService loginService;
    private final SessionService sessionService;

    AuthController(LoginService loginService, SessionService sessionService) {
        this.loginService = loginService;
        this.sessionService = sessionService;
    }

    @RequestLimit(RequestLimit.Action.LOGIN)
    @PostMapping("/login-requests")
    @ResponseStatus(HttpStatus.CREATED)
    StartedLogin startLogin(@Valid @RequestBody StartLoginRequest request) {
        return loginService.start(request.phone());
    }

    @RequestLimit(RequestLimit.Action.LOGIN)
    @PostMapping("/login-requests/{id}/confirm")
    TokenPair confirmLogin(@PathVariable UUID id, @Valid @RequestBody ConfirmLoginRequest request) {
        return loginService.confirm(id, request.code(), Optional.ofNullable(request.language()));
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

    record StartLoginRequest(@NotNull @Pattern(regexp = "\\+[1-9]\\d{7,14}") String phone) {}

    /**
     * @param language kirish sahifasida tanlangan til. Admin panel uni yubormaydi
     */
    record ConfirmLoginRequest(
            @NotNull @Pattern(regexp = "\\d{6}") String code, Language language) {}

    record RefreshRequest(@NotBlank @Size(max = 200) String refreshToken) {}
}
