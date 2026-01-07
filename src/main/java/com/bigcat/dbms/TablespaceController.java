package com.bigcat.dbms;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.ModelAndView;

/**
 * 表空间
 */
@Controller
@RequestMapping("dbms/tablespace")
public class TablespaceController {

    /**
     * 创建表空间
     *
     * @return
     */
    @GetMapping("create")
    public ModelAndView create() {
        ModelAndView modelAndView = new ModelAndView("tablespace");
        return modelAndView;
    }

}
