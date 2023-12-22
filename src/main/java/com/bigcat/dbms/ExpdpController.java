package com.bigcat.dbms;

import com.bigcat.dbms.utils.DataPumpUtil;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.ModelAndView;

import javax.naming.AuthenticationException;
import javax.servlet.http.HttpServletRequest;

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
    @Value("${default-export-version:}")
    private String DEFAULT_EXPORT_VERSION;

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
        //默认导出版本
        modelAndView.addObject("expdp_version", DEFAULT_EXPORT_VERSION);
        return modelAndView;
    }


    @PostMapping("exec")
    @ResponseBody
    public void exec(@RequestParam("cmd") String cmd,
                     HttpServletRequest request)
            throws AuthenticationException {
        String user = LoginController.getAuthName(request, true);
        DataPumpUtil.exec(user, cmd, "expdp");
    }
}
