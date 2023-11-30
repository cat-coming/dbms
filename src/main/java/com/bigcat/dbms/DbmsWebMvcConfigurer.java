package com.bigcat.dbms;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Component;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

/**
 * 身份校验
 */
@Component
public class DbmsWebMvcConfigurer implements WebMvcConfigurer {
    protected Logger logger = LoggerFactory.getLogger(DbmsWebMvcConfigurer.class);

    @Override
    public void addInterceptors(InterceptorRegistry registry) {
        InterceptorRegistration interceptorRegistration = registry.addInterceptor(new HandlerInterceptor() {
            @Override
            public boolean preHandle(HttpServletRequest request, HttpServletResponse response, Object handler)
                    throws Exception {
                if (handler instanceof HandlerMethod) {
                    String qs = request.getQueryString();
                    logger.info("{}->{}:{}{}", request.getRemoteHost(), request.getMethod(), request.getRequestURI(), qs == null ? "" : "?" + qs);
                    Cookie[] cookies = request.getCookies();
                    if (cookies != null) {
                        for (Cookie cookie : cookies) {
                            if (LoginController.AUTH_NAME_TAG.equals(cookie.getName())) {
                                String value = cookie.getValue();
                                if (value != null && value.length() > 0)
                                    return true;
                            }
                        }
                    }
                    response.sendRedirect("/login");
                    return false;
                }
                return true;
            }
        });
        interceptorRegistration.excludePathPatterns("/static/**", "/login", "/**.js", "/**.css");
    }
}
