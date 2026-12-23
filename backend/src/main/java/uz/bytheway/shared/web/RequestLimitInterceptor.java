package uz.bytheway.shared.web;

import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.security.Principal;
import org.springframework.stereotype.Component;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;
import uz.bytheway.shared.BusinessException;

@Component
class RequestLimitInterceptor implements HandlerInterceptor, WebMvcConfigurer {

    private final RequestLimitProperties limits;
    private final RequestCounter counter;

    RequestLimitInterceptor(RequestLimitProperties limits, RequestCounter counter) {
        this.limits = limits;
        this.counter = counter;
    }

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        registry.addInterceptor(this);
    }

    @Override
    public boolean preHandle(
            HttpServletRequest request, HttpServletResponse response, Object handler) {
        if (!(handler instanceof HandlerMethod method)) {
            return true;
        }
        RequestLimit limit = method.getMethodAnnotation(RequestLimit.class);
        if (limit == null
                || counter.allows(limit.value(), callerOf(request), limits.of(limit.value()))) {
            return true;
        }
        throw new BusinessException(
                BusinessException.Kind.TOO_MANY,
                "TOO_MANY_REQUESTS",
                "Juda ko'p urinish, birozdan keyin qayta urinib ko'ring");
    }

    /** Kirgan odam ID'si, kirmagan odamning esa tarmoq manzili bo'yicha sanaladi. */
    private static String callerOf(HttpServletRequest request) {
        Principal user = request.getUserPrincipal();
        return user == null ? request.getRemoteAddr() : user.getName();
    }
}
