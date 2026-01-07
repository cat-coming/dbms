package com.bigcat.dbms;

import com.bigcat.dbms.utils.DataPumpUtil;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.ModelAndView;

import javax.naming.AuthenticationException;
import javax.servlet.ServletOutputStream;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileNotFoundException;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.*;

/**
 * 导入导出目录，文件上传，下载
 */
@Controller
@RequestMapping("dpdump")
public class DpdumpController {

    @Value("${spring.datasource.druid.username}")
    private String username;
    @Value("${spring.datasource.druid.password}")
    private String password;
    @Value("${backup.directory}")
    private String backupDirectory;

    @GetMapping({"/", "directory"})
    @ResponseBody
    public ModelAndView directory() {
        ModelAndView modelAndView = new ModelAndView("dpdump");
        File dir = new File(backupDirectory + File.separator);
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
        modelAndView.addObject("rows_total", fileList.size());
        modelAndView.addObject("directory", backupDirectory);
        modelAndView.addObject("username", username);
        modelAndView.addObject("password", password);
        return modelAndView;
    }

    /**
     * 上传文件
     *
     * @return 上传成功跳转到列表页面
     * @throws IOException 上传文件大小超过1048576bytes会报错，通过修改配置文件允许。
     */
    @PostMapping("upload")
    @ResponseBody
    public void upload(MultipartFile dumpfile, HttpServletResponse response)
            throws IOException {
        //将临时文件转储到指定目录,如果存在同名文件，则会报FileUploadException异常，tomcat:Cannot write uploaded file to disk!
        dumpfile.transferTo(new File(backupDirectory + File.separator + dumpfile.getOriginalFilename()));
        //上传成功，刷新列表页面
        response.sendRedirect("/dpdump/directory");
    }

    /**
     * 下载转储文件下载
     *
     * @throws FileNotFoundException
     */
    @GetMapping("download/{name}")
    @ResponseBody
    public void download(@PathVariable("name") String fileName, HttpServletResponse response)
            throws IOException {
        File file = new File(backupDirectory + File.separator + fileName);
        if (file.exists()) {
            FileInputStream fileInputStream = new FileInputStream(file);
            ServletOutputStream outputStream = response.getOutputStream();
            byte[] rb = new byte[1024];
            int size = fileInputStream.read(rb);
            while (size > 0) {
                outputStream.write(rb, 0, size);
                outputStream.flush();
                size = fileInputStream.read(rb);
            }
            fileInputStream.close();
            outputStream.close();
        } else
            throw new FileNotFoundException(fileName);
    }

    /**
     * 删除转储文件
     *
     * @throws IOException
     */
    @GetMapping("delete/{name}")
    public void delete(@PathVariable("name") String fileName, HttpServletResponse response)
            throws IOException {
        File file = new File(backupDirectory + File.separator + fileName);
        if (file.exists()) {
            if (file.delete())
                response.sendRedirect("/dpdump/directory");
            else
                throw new RuntimeException("文件删除失败，请检查文件是否正在使用。");
        } else
            throw new FileNotFoundException(fileName);
    }

    /**
     * 导入
     *
     * @param sysAcc    账号
     * @param sysPwd    密码
     * @param instance  实例
     * @param directory 目录
     * @param dumpfile  转储文件
     * @param old_ts    原表空间
     * @param old_sc    原架构名（用户名）
     * @param new_ts    新表空间
     * @param new_sc    新架构名（用户名）
     * @param query     过滤
     * @param request
     * @throws AuthenticationException
     */
    @PostMapping("impdp")
    @ResponseBody
    public void impdp(@RequestParam("acc") String sysAcc,
                      @RequestParam("pwd") String sysPwd,
                      @RequestParam("instance") String instance,
                      @RequestParam("directory") String directory,
                      @RequestParam("dumpfile") String dumpfile,
                      @RequestParam("old_ts") String old_ts,
                      @RequestParam("old_sc") String old_sc,
                      @RequestParam("new_ts") String new_ts,
                      @RequestParam("new_sc") String new_sc,
                      @RequestParam("query") String query,
                      HttpServletRequest request)
            throws AuthenticationException {
        String user = LoginController.getAuthName(request, true);
        StringBuffer cmd = new StringBuffer();
        cmd.append("IMPDP ");
        cmd.append(String.format("%s/%s@%s", sysAcc, sysPwd, instance));

        SimpleDateFormat dateFormat = new SimpleDateFormat("yyMMdd");
        String dv = dateFormat.format(new Date());
        cmd.append(String.format(" JOB_NAME=%s_IMPDP_%s", new_sc, dv));
        cmd.append(" DIRECTORY=" + directory);
        cmd.append(" DUMPFILE=" + dumpfile);
        cmd.append(" SCHEMAS=" + old_sc);
        if (!old_ts.equalsIgnoreCase(new_ts))
            cmd.append(String.format(" REMAP_TABLESPACE=%s:%s", old_ts, new_ts));
        if (!old_sc.equalsIgnoreCase(new_sc))
            cmd.append(String.format(" REMAP_SCHEMA=%s:%s", old_sc, new_sc));
        if (query.length() > 0) {
            cmd.append(" QUERY=");
            String[] names = query.toUpperCase(Locale.ROOT).split(",");
            for (int i = 0; i < names.length; i++) {
                String name = names[i].trim();
                if (name.length() == 0) continue;
                if (i > 0) cmd.append(",");
                cmd.append(old_sc + ".\\\"" + name + "\\\":\\\"WHERE 1=2\\\"");
            }
        }

        cmd.append(String.format(" LOGFILE=%s-%s-%sI.LOG", new_ts, new_sc, dv));
        DataPumpUtil.exec(user, cmd.toString(), "impdp");
    }
}
