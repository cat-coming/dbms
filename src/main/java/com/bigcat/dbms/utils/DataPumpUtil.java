package com.bigcat.dbms.utils;

import java.io.BufferedWriter;
import java.io.File;
import java.io.FileWriter;

/**
 * 数据泵工具
 */
public class DataPumpUtil {
    private DataPumpUtil() {
    }

    /**
     * 执行命令
     *
     * @param cmd
     */
    public static void exec(String user, String cmd, String type) {
        try {
            String os_name = System.getProperty("os.name");
            String suffix;
            if (os_name.contains("Windows")) {
                suffix = ".bat";
            } else if (os_name.contains("Linux")) {
                suffix = ".sh";
            } else {
                throw new RuntimeException("不支持的操作系统类型：" + os_name);
            }

            File tempDir = new File(System.getProperty("user.dir") + File.separatorChar + "temp");
            if (!tempDir.exists())
                tempDir.mkdir();
            File tempFile = File.createTempFile(type, suffix, tempDir);
            BufferedWriter writer = new BufferedWriter(new FileWriter(tempFile));
            //批处理文件百分号要转义
            System.out.println(cmd);
            writer.write(":" + user);
            String NEW_LINE = System.getProperty("line.separator");
            writer.write(NEW_LINE);
            writer.write(cmd.replaceAll("%", "%%"));
            writer.close();

            String path = tempFile.getPath();
            System.out.println(path);
            Process exec = Runtime.getRuntime().exec(path);
            System.out.println("命令已提交系统执行Alive=" + exec.isAlive() + "，稍后可转到对应任务界面查看");
        } catch (Exception e) {
            throw new RuntimeException(e.getMessage());
        }
    }
}
