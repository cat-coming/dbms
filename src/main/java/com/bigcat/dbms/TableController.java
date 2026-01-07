package com.bigcat.dbms;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;

/**
 * 展示表或视图的数据
 */
@Controller
@RequestMapping({"table", "view"})
public class TableController {

    @GetMapping("{name}")
    @ResponseBody
    public ModelAndView list(@PathVariable("name") String form) {
        throw new UnsupportedOperationException("展示表的行列数据");
    }
}
