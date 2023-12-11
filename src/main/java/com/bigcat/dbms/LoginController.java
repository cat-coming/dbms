package com.bigcat.dbms;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

import javax.naming.AuthenticationException;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;

/**
 * 身份认证
 */
@Controller
public class LoginController {
    /**
     * 获取认证用户名
     *
     * @param request      请求
     * @param nullThrowing 为空就抛异常
     * @return 有可能为空
     */
    public static String getAuthName(HttpServletRequest request, boolean nullThrowing)
            throws AuthenticationException {
        Cookie[] cookies = request.getCookies();
        if (cookies != null) {
            for (Cookie cookie : cookies) {
                if (LoginController.AUTH_NAME_TAG.equals(cookie.getName())) {
                    return cookie.getValue();
                }
            }
        }
        if (nullThrowing) {
            throw new AuthenticationException("身份认证异常");
        } else {
            return null;
        }
    }

    @GetMapping("login")
    public ModelAndView login(@RequestParam(name = "error", required = false) String error,
                              HttpServletRequest request,
                              HttpServletResponse response)
            throws IOException, AuthenticationException {
        ModelAndView modelAndView = new ModelAndView("login");
        //检测是否已登录，如果已登录，则跳转到/目录
        String authName = getAuthName(request, false);
        if (authName != null) {
            response.sendRedirect("/config");
        }
        modelAndView.addObject("error", error);
        return modelAndView;
    }

    /**
     * 退出
     */
    @GetMapping("logout")
    public void logout(HttpServletResponse response)
            throws IOException {
        //注销
        Cookie cn = new Cookie(AUTH_NAME_TAG, "");
        cn.setMaxAge(0);
        response.addCookie(cn);
        //跳转到登录页面
        response.sendRedirect("/login");
    }

    @Value("${spring.datasource.druid.password:}")
    private String authentication_code;

    public final static String AUTH_NAME_TAG = "auth-name";

    @PostMapping("login")
    public void doLogin(String authName, String authCode, HttpServletResponse response)
            throws IOException {
        if (authName.length() > 1 && authentication_code.equals(authCode)) {
            Cookie cn = new Cookie(AUTH_NAME_TAG, URLEncoder.encode(authName, "UTF-8"));
            cn.setPath("/");
            cn.setHttpOnly(true);
            //过期时间  -1=会话有效（默认），0=马上过期（删除），大于0=保存多少秒（关闭浏览器也在）
            cn.setMaxAge(-1);
            response.addCookie(cn);
            //跳到配置页
            response.sendRedirect("/config");
        } else {
            response.sendRedirect("/login?error=" + URLEncoder.encode("认证失败！", "utf-8"));
        }
    }
}
