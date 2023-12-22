package com.bigcat.dbms;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;

import javax.naming.AuthenticationException;
import javax.servlet.http.HttpServletRequest;
import java.util.Properties;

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
    @Value("${default-export-version:}")
    private String DEFAULT_EXPORT_VERSION;

    @GetMapping({"", "config"})
    public ModelAndView config(HttpServletRequest request)
            throws AuthenticationException {
        String authName = LoginController.getAuthName(request, true);
        //首页只是确认数据库连接信息的
        ModelAndView modelAndView = new ModelAndView("config");

        //os环境
        modelAndView.addObject("os_arch", System.getProperty("os.arch"));
        modelAndView.addObject("os_name", System.getProperty("os.name"));

        //运行时
        modelAndView.addObject("rt_PID", System.getProperty("PID"));
        modelAndView.addObject("rt_user_dir", System.getProperty("user.dir"));
        modelAndView.addObject("rt_paging_row_size", PAGING_ROW_SIZE);
        modelAndView.addObject("rt_default_export_version", DEFAULT_EXPORT_VERSION);
        modelAndView.addObject("rt_auth_name", authName);

        //数据库
        modelAndView.addObject("db_url", url);
        modelAndView.addObject("db_driver", driver);
        modelAndView.addObject("db_username", username);
        modelAndView.addObject("db_password", password);
        modelAndView.addObject("db_backup", backup);

        return modelAndView;
    }

    /**
     * 获取系统属性
     *
     * @return
     */
    @GetMapping("allProperty")
    @ResponseBody
    public String allProperty() {
        Properties properties = System.getProperties();
        StringBuffer stringBuffer = new StringBuffer();
        properties.forEach((k, v) -> {
            stringBuffer.append(k);
            stringBuffer.append("=");
            stringBuffer.append(v);
            stringBuffer.append("<br />");
        });
        return stringBuffer.toString();
    }
}
