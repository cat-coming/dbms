package com.bigcat.dbms;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;

/**
 * 导出
 */
@Controller
@RequestMapping("expdp")
public class ExpdpController {

    @Value("${spring.datasource.druid.username}")
    private String username;
    @Value("${spring.datasource.druid.password}")
    private String password;
    @Value("${backup.directory}")
    private String backup;

    @GetMapping("{tablespace}/{username}")
    @ResponseBody
    public ModelAndView user(
            @PathVariable("tablespace") String tablespace,
            @PathVariable("username") String user
    ) {
        ModelAndView modelAndView = new ModelAndView("expdp");
        modelAndView.addObject("expdp_tablespace", tablespace);
        modelAndView.addObject("expdp_username", user);
        //导出时使用的系统账户
        modelAndView.addObject("expdp_account", username);
        return modelAndView;
    }

}
