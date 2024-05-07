package com.bigcat.dbms;

import com.bigcat.dbms.model.RestResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.bind.annotation.RestController;

import java.util.UUID;

@RestController
@RequestMapping("token")
public class TokenController {
    @GetMapping("get")
    @ResponseBody
    public RestResult get(String user) {
        return user == null
                ? RestResult.fail("用户名不能为空")
                : RestResult.success(user + "." + UUID.randomUUID().toString().replaceAll("-", ""), user);
    }
}
