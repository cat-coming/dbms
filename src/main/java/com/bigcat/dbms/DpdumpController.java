package com.bigcat.dbms;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;

import java.io.File;
import java.text.SimpleDateFormat;
import java.util.*;

//导入导出目录，文件上传，下载
@Controller
@RequestMapping("dpdump")
public class DpdumpController {

    @Value("${backup.directory}")
    private String backup;


    @GetMapping("directory")
    @ResponseBody
    public ModelAndView user() {
        ModelAndView modelAndView = new ModelAndView("dpdump");
        File dir = new File(backup + File.separator);
        File[] files = dir.listFiles(pathname -> pathname.getName().toUpperCase(Locale.ROOT).endsWith(".DMP"));
        List<HashMap<String, Object>> fileList = new ArrayList<>();

        SimpleDateFormat dateFormat = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");

        for (File file : files) {
            if (file.isFile()) {
                HashMap<String, Object> fileMap = new HashMap<>();
                fileMap.put("NAME", file.getName());
                fileMap.put("UPDATE_TIME", dateFormat.format(new Date(file.lastModified())));
                fileMap.put("FILE_SIZE", file.length() / 1024 / 1024);
                fileList.add(fileMap);
            }
        }
        modelAndView.addObject("fileList", fileList);
        modelAndView.addObject("directory", backup);
        return modelAndView;
    }
}
