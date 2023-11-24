package com.bigcat.dbms;

import com.bigcat.dbms.utils.DataPumpUtil;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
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
        modelAndView.addObject("expdp_schemas", user);
        //导出时使用的系统账户
        modelAndView.addObject("expdp_account", username);
        modelAndView.addObject("expdp_password", password);
        return modelAndView;
    }


    @PostMapping("exec")
    @ResponseBody
    public String exec(String cmd, String filter) {
        System.out.println("cmd:" + cmd);
        System.out.println("f:" + filter);
        //创建参数文件，并加入到CMD中的PARFILE中
        DataPumpUtil.exec(cmd);
        return "OK";
    }
}
