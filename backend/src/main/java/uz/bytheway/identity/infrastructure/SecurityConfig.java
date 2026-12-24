package uz.bytheway.identity.infrastructure;

import java.util.UUID;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.convert.converter.Converter;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.authentication.AbstractAuthenticationToken;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.core.authority.AuthorityUtils;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.server.resource.InvalidBearerTokenException;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationToken;
import org.springframework.security.web.SecurityFilterChain;
import uz.bytheway.identity.domain.Role;
import uz.bytheway.identity.domain.UserRepository;
import uz.bytheway.identity.domain.UserStatus;

@Configuration
class SecurityConfig {

    @Bean
    SecurityFilterChain apiSecurity(HttpSecurity http, UserRepository users) throws Exception {
        return http.csrf(csrf -> csrf.disable()) // token sarlavhada keladi, cookie ishlatilmaydi
                .sessionManagement(
                        session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(requests ->
                        requests.requestMatchers(
                                        "/api/v1/auth/**",
                                        "/actuator/health/**",
                                        "/v3/api-docs/**",
                                        "/swagger-ui/**",
                                        "/swagger-ui.html",
                                        "/error")
                                .permitAll()
                                .requestMatchers(
                                        "/api/v1/admin/administrators/**",
                                        "/api/v1/admin/settings/**")
                                .hasRole(Role.ADMIN.name())
                                .requestMatchers("/api/v1/admin/**")
                                .hasAnyRole(Role.ADMIN.name(), Role.MODERATOR.name())
                                .anyRequest()
                                .authenticated())
                .oauth2ResourceServer(server ->
                        server.jwt(jwt ->
                                        jwt.jwtAuthenticationConverter(activeUserConverter(users)))
                                .authenticationEntryPoint((request, response, exception) ->
                                        writeProblem(
                                                response,
                                                HttpStatus.UNAUTHORIZED,
                                                "UNAUTHENTICATED"))
                                .accessDeniedHandler((request, response, exception) ->
                                        writeProblem(
                                                response, HttpStatus.FORBIDDEN, "ACCESS_DENIED")))
                .build();
    }

    /**
     * Huquq tokendan emas, bazadan olinadi: bloklangan odam ham, huquqi olingan administrator ham
     * token muddati tugashini kutmay darrov to'xtaydi.
     */
    private static Converter<Jwt, AbstractAuthenticationToken> activeUserConverter(
            UserRepository users) {
        return jwt -> {
            Role role =
                    users.findRole(UUID.fromString(jwt.getSubject()), UserStatus.ACTIVE)
                            .orElseThrow(
                                    () -> new InvalidBearerTokenException("User is not active"));
            return new JwtAuthenticationToken(
                    jwt, AuthorityUtils.createAuthorityList("ROLE_" + role));
        };
    }

    private static void writeProblem(
            jakarta.servlet.http.HttpServletResponse response, HttpStatus status, String code)
            throws java.io.IOException {
        response.setStatus(status.value());
        response.setContentType(MediaType.APPLICATION_PROBLEM_JSON_VALUE);
        response.getWriter()
                .write(
                        "{\"title\":\"%s\",\"status\":%d,\"code\":\"%s\"}"
                                .formatted(status.getReasonPhrase(), status.value(), code));
    }
}
