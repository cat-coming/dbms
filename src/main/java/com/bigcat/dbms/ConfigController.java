package com.bigcat.dbms;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.ModelAndView;

import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServletRequest;

/**
 * 运行配置，映射application文件
 */
@Controller
@RequestMapping("/")
public class ConfigController {

    @Value("${spring.datasource.druid.username}")
    private String username;
    @Value("${spring.datasource.druid.password}")
    private String password;
    @Value("${spring.datasource.druid.url}")
    private String url;
    @Value("${spring.datasource.druid.driver-class-name}")
    private String driver;
    @Value("${backup.directory}")
    private String backup;
    @Value("${table-page-row-size:20}")
    private int PAGING_ROW_SIZE = 20;

    @GetMapping({"", "config"})
    public ModelAndView config(HttpServletRequest request) {
        //首页只是确认数据库连接信息的
        ModelAndView modelAndView = new ModelAndView("config");
        modelAndView.addObject("url", url);
        modelAndView.addObject("driver", driver);
        modelAndView.addObject("username", username);
        modelAndView.addObject("password", password);
        modelAndView.addObject("backup", backup);
        modelAndView.addObject("paging_row_size", PAGING_ROW_SIZE);
        Cookie[] cookies = request.getCookies();
        for (Cookie cookie : cookies) {
            if (LoginController.AUTH_NAME_TAG.equals(cookie.getName())) {
                modelAndView.addObject("auth_name", cookie.getValue());
                break;
            }
        }
        return modelAndView;
    }
}
