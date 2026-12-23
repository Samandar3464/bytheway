package uz.bytheway.identity.infrastructure;

import java.util.UUID;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import org.springframework.core.convert.converter.Converter;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.security.authentication.AbstractAuthenticationToken;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.oauth2.jwt.Jwt;
import org.springframework.security.oauth2.server.resource.InvalidBearerTokenException;
import org.springframework.security.oauth2.server.resource.authentication.JwtAuthenticationConverter;
import org.springframework.security.oauth2.server.resource.authentication.JwtGrantedAuthoritiesConverter;
import org.springframework.security.web.SecurityFilterChain;
import uz.bytheway.identity.domain.UserRepository;
import uz.bytheway.identity.domain.UserStatus;

@Configuration
class SecurityConfig {

    /** Skript faqat o'zimizdan va Telegram'dan, hujjat rasmlari esa blob orqali ochiladi. */
    private static final String ADMIN_PANEL_POLICY =
            "default-src 'none'; script-src 'self' https://oauth.telegram.org; style-src 'self';"
                    + " connect-src 'self'; img-src 'self' blob:; base-uri 'none';"
                    + " form-action 'none'; frame-ancestors 'none'";

    /** Sahifaning o'zi ochiq, undagi ma'lumot /api/v1/admin/** orqali himoyalangan. */
    @Bean
    @Order(1)
    SecurityFilterChain adminPanelSecurity(HttpSecurity http) throws Exception {
        return http.securityMatcher("/admin", "/admin/**")
                .sessionManagement(
                        session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
                .authorizeHttpRequests(requests -> requests.anyRequest().permitAll())
                .headers(headers ->
                        headers.contentSecurityPolicy(
                                policy -> policy.policyDirectives(ADMIN_PANEL_POLICY)))
                .build();
    }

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
                                .requestMatchers("/api/v1/admin/**")
                                .hasRole("ADMIN")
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

    /** Access token muddati tugashini kutmaydi: bloklangan foydalanuvchi darrov to'xtaydi. */
    private static Converter<Jwt, AbstractAuthenticationToken> activeUserConverter(
            UserRepository users) {
        JwtAuthenticationConverter roles = roleConverter();
        return jwt -> {
            UUID userId = UUID.fromString(jwt.getSubject());
            if (!users.existsByIdAndStatus(userId, UserStatus.ACTIVE)) {
                throw new InvalidBearerTokenException("User is not active");
            }
            return roles.convert(jwt);
        };
    }

    private static JwtAuthenticationConverter roleConverter() {
        JwtGrantedAuthoritiesConverter authorities = new JwtGrantedAuthoritiesConverter();
        authorities.setAuthoritiesClaimName(JwtAccessTokenIssuer.ROLE_CLAIM);
        authorities.setAuthorityPrefix("ROLE_");
        JwtAuthenticationConverter converter = new JwtAuthenticationConverter();
        converter.setJwtGrantedAuthoritiesConverter(authorities);
        return converter;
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
