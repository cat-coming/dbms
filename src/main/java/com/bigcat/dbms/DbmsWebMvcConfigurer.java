package com.bigcat.dbms;

import org.apache.catalina.connector.Connector;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.web.embedded.tomcat.TomcatServletWebServerFactory;
import org.springframework.context.annotation.Bean;
import org.springframework.stereotype.Component;
import org.springframework.web.method.HandlerMethod;
import org.springframework.web.servlet.HandlerInterceptor;
import org.springframework.web.servlet.config.annotation.InterceptorRegistration;
import org.springframework.web.servlet.config.annotation.InterceptorRegistry;
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.util.ArrayList;
import java.util.List;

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
                    String token = request.getHeader("token");
                    if (token != null && token.length() > 0 && token.indexOf(".") > 0) {
                        String[] split = token.split("\\.");
                        if (split[0].length() > 0 && split[1].length() > 0)
                            return true;
                    }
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
        interceptorRegistration.excludePathPatterns("/static/**", "/login", "/token/*", "/**.js", "/**.css");
    }

    @Value("${server.additionalPorts}")
    private String additionalPorts;

    /**
     * 监听多个端口
     *
     * @return
     */
    @Bean
    public TomcatServletWebServerFactory servletContainer() {
        TomcatServletWebServerFactory tomcat = new TomcatServletWebServerFactory();
        Connector[] additionalConnectors = this.additionalConnector();
        if (additionalConnectors != null && additionalConnectors.length > 0) {
            tomcat.addAdditionalTomcatConnectors(additionalConnectors);
        }
        return tomcat;
    }

    private Connector[] additionalConnector() {
        if (this.additionalPorts == null && this.additionalPorts.length() > 0) {
            return null;
        }
        // port pressed, split
        String[] ports = this.additionalPorts.split(",");
        List<Connector> result = new ArrayList<>();
        for (String port : ports) {
            Connector connector = new Connector("org.apache.coyote.http11.Http11NioProtocol");
            connector.setScheme("http");
            connector.setPort(Integer.parseInt(port));
            result.add(connector);
            logger.info("添加Web监听端口[http://localhost:{}]", port);
        }
        return result.toArray(new Connector[]{});
    }
}
