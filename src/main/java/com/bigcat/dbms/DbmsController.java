package com.bigcat.dbms;

import com.bigcat.dbms.model.Config;
import com.google.gson.Gson;
import com.google.gson.stream.JsonReader;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.ModelAndView;

import javax.annotation.Resource;
import javax.servlet.http.HttpServletRequest;
import javax.sql.DataSource;
import java.io.*;
import java.nio.charset.StandardCharsets;
import java.sql.*;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;

/**
 * DBMS 公共类，专门展示列表的，加载Config目录中的配置文件
 */
@Controller
@RequestMapping("dbms")
public class DbmsController {
    protected Logger logger = LoggerFactory.getLogger(DbmsController.class);

    //数据源
    @Resource
    private DataSource dataSource;

    /**
     * 测试连接
     *
     * @return 连接用户
     * @throws SQLException
     */
    @GetMapping("test")
    @ResponseBody
    public String test()
            throws SQLException {
        Connection connection = dataSource.getConnection();
        try {
            DatabaseMetaData metaData = connection.getMetaData();
            return metaData.getUserName() + "连接成功";
        } finally {
            if (connection != null) connection.close();
        }
    }

    /**
     * 刷新配置
     *
     * @return OK
     */
    @GetMapping("refresh-config")
    @ResponseBody
    public String refreshConfig() {
        configMap.clear();
        return "OK";
    }

    //序列化
    Gson gson = new Gson();
    //配置缓存
    HashMap<String, Config> configMap = new HashMap<>();

    @Value("${table-page-row-size:20}")
    private int PAGING_ROW_SIZE = 20;

    @GetMapping("{type}")
    @ResponseBody
    public ModelAndView list(@PathVariable("type") String type,
                             @RequestParam(name = "display", defaultValue = "dbms", required = false) String display,
                             HttpServletRequest request)
            throws SQLException, IOException {
        Config config = getConfig(type);
        ModelAndView modelAndView = new ModelAndView(display);
        modelAndView.addObject("table_describe", config.getDescribe());
        modelAndView.addObject("table_head", config.getHead());
        modelAndView.addObject("table_head_size", config.getHead().length);
        modelAndView.addObject("table_head_field", config.getField());
        String sql = replaceParameter(config.getSql(), request);
        List<HashMap<String, Object>> data = getData(sql, 1, config.getField());
        boolean more_data = data.size() > PAGING_ROW_SIZE;
        modelAndView.addObject("table_body", more_data ? data.subList(0, PAGING_ROW_SIZE) : data);
        modelAndView.addObject("table_body_operation", config.getOperation());
        modelAndView.addObject("table_body_more", more_data);
        modelAndView.addObject("dbms_type", type.toUpperCase(Locale.ROOT));
        modelAndView.addObject("dbms_type_qs", request.getQueryString());
        modelAndView.addObject("dbms_type_create", config.getCreate());
        modelAndView.addObject("dbms_type_help", config.getHelp());
        return modelAndView;
    }

    private String replaceParameter(String sql, HttpServletRequest request) {
        //参数替换
        if (sql.contains("{") && sql.contains("}")) {
            sql = sql.replaceAll("\\{OWNER\\}", request.getParameter("OWNER"));
            sql = sql.replaceAll("\\{TABLESPACE\\}", request.getParameter("TABLESPACE"));
            sql = sql.replaceAll("\\{TABLE_NAME\\}", request.getParameter("TABLE_NAME"));
        }
        return sql;
    }

    private Config getConfig(String type)
            throws IOException {

        if (configMap.containsKey(type)) {
            return configMap.get(type);
        } else {
            File file = new File("config/" + type + ".json");
            //有重写
            InputStream resourceAsStream = file.exists() ? new FileInputStream(file) :
                    Thread.currentThread().getContextClassLoader().getResourceAsStream("config/" + type + ".json");
            if (resourceAsStream == null) {
                throw new RuntimeException("请求异常，找不到配置文件：" + type);
            } else {
                JsonReader jsonReader = gson.newJsonReader(new InputStreamReader(resourceAsStream, StandardCharsets.UTF_8));
                Config config = gson.fromJson(jsonReader, Config.class);
                //读完释放流
                resourceAsStream.close();
                if (config == null)
                    throw new RuntimeException("配置格式错误");
                configMap.put(type, config);
                return config;
            }
        }
    }

    /**
     * 获取查询结果
     *
     * @param sql    查询语句
     * @param fields 返回字段
     * @return map list
     * @throws SQLException
     */
    private List<HashMap<String, Object>> getData(String sql, int pageIndex, String[] fields)
            throws SQLException {
        Connection connection = dataSource.getConnection();
        try {
            Statement statement = connection.createStatement();
            String pagingSql = getPagingSql(sql, pageIndex);
            ResultSet resultSet = statement.executeQuery(pagingSql);

            List<HashMap<String, Object>> list = new ArrayList<>();
            while (resultSet.next()) {
                HashMap<String, Object> row = new HashMap<>();
                for (String name : fields) {
                    row.put(name, resultSet.getObject(name));
                }
                list.add(row);
            }
            return list;
        } finally {
            connection.close();
        }
    }

    /**
     * 获取分页SQL
     *
     * @param sql
     * @param pageIndex
     * @return
     */
    protected String getPagingSql(String sql, int pageIndex) {
        return String.format("SELECT * FROM (SELECT T.*, ROWNUM T_ROWNUM FROM (%s) T) P WHERE P.T_ROWNUM BETWEEN %s AND %s",
                sql,
                (pageIndex - 1) * PAGING_ROW_SIZE + 1,
                pageIndex * PAGING_ROW_SIZE + 1);
    }

    /**
     * 分页
     *
     * @param type      类型
     * @param pageIndex 页数
     * @return
     * @throws IOException
     * @throws SQLException
     */
    @GetMapping("paging/{type}/{pageIndex}")
    @ResponseBody
    public String getPagingData(@PathVariable("type") String type,
                                @PathVariable("pageIndex") int pageIndex,
                                HttpServletRequest request)
            throws IOException, SQLException {
        Config config = getConfig(type);
        String sql = replaceParameter(config.getSql(), request);
        List<HashMap<String, Object>> data = getData(sql, pageIndex, config.getField());

        HashMap<String, Object> result = new HashMap<>();
        boolean more = data.size() > PAGING_ROW_SIZE;
        result.put("more", more);
        result.put("field", config.getField());
        result.put("data", more ? data.subList(0, PAGING_ROW_SIZE) : data);
        return gson.toJson(result);
    }

    /**
     * 执行控制
     *
     * @param type    类型
     * @param control 控制
     * @return 执行结果
     * @deprecated 暂时不用
     */
    @ResponseBody
    @PostMapping("{type}/{control}")
    @Deprecated
    public String control(@PathVariable("type") String type,
                          @PathVariable("control") String control) {
        return "对" + type + "执行" + control;
    }

    /**
     * 执行DDL
     *
     * @param cmd 指令内容
     * @return
     */
    @ResponseBody
    @PostMapping("exec/ddl")
    public void exec_ddl(String cmd, HttpServletRequest request)
            throws SQLException {
        Connection connection = dataSource.getConnection();
        try {
            Statement statement = connection.createStatement();
            //如果没有返回受影响的行数，则返回0，比如执行DDL。插入、修改和删除才会返回行数。
            logger.info("{} exec ddl:{}", request.getRemoteHost(), cmd);
            statement.executeUpdate(cmd);
        } finally {
            connection.close();
        }
    }
}
