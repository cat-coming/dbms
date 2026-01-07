package com.bigcat.dbms;

import com.bigcat.dbms.model.Column;
import com.bigcat.dbms.model.Config;
import com.bigcat.dbms.model.RestResult;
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
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;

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
    public RestResult test()
            throws SQLException {
        Connection connection = dataSource.getConnection();
        try {
            DatabaseMetaData metaData = connection.getMetaData();
            return RestResult.success(metaData.getUserName(), "连接成功");
        } catch (SQLException e) {
            return RestResult.fail(e.getMessage());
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
        modelAndView.addObject("table_title", config.getTitle());
        modelAndView.addObject("page_refresh", config.getRefresh());
        modelAndView.addObject("table_describe", config.getDescribe());
        Column[] columns = config.getColumns();
        if (columns == null)
            throw new RuntimeException("配置" + type + "缺少列信息");
        modelAndView.addObject("table_columns", columns);
        modelAndView.addObject("table_columns_size", columns.length);
        String sql = replaceParameter(config.getQuery().getSql(), request);
        List<HashMap<String, Object>> data = getData(sql, 1, columns);
        boolean more_data = data.size() > PAGING_ROW_SIZE;
        modelAndView.addObject("table_body", more_data ? data.subList(0, PAGING_ROW_SIZE) : data);
        modelAndView.addObject("rows_total", getRowsTotal(sql));
        modelAndView.addObject("dbms_type_function", config.getFunctions());
        modelAndView.addObject("table_body_operation", config.getOperations());
        modelAndView.addObject("table_body_more", more_data);
        modelAndView.addObject("dbms_type", type);
        modelAndView.addObject("dbms_type_help", config.getHelp());
        return modelAndView;
    }

    //获取汇总数据
    private long getRowsTotal(String sql)
            throws SQLException {
        Connection connection = dataSource.getConnection();
        try {
            Statement statement = connection.createStatement();
            ResultSet resultSet = statement.executeQuery(String.format("SELECT COUNT(*) RT FROM (%s) ST", sql));
            if (resultSet.next()) {
                return resultSet.getLong("RT");
            }
            return 0;
        } finally {
            connection.close();
        }
    }

    private String replaceParameter(String sql, HttpServletRequest request) {
        //参数替换
        if (sql.contains("{") && sql.contains("}")) {
            //TODO 使用正则替换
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
     * @param sql     查询语句
     * @param columns 要查询的列模型，和query中的select对应
     * @return map list
     * @throws SQLException
     */
    private List<HashMap<String, Object>> getData(String sql, int pageIndex, Column[] columns)
            throws SQLException {
        Connection connection = dataSource.getConnection();
        try {
            Statement statement = connection.createStatement();
            String pagingSql = getPagingSql(sql, pageIndex);
            ResultSet resultSet = statement.executeQuery(pagingSql);

            List<HashMap<String, Object>> list = new ArrayList<>();
            while (resultSet.next()) {
                HashMap<String, Object> row = new HashMap<>();
                for (Column column : columns) {
                    row.put(column.getField(), resultSet.getObject(column.getField()));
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
        String sql = replaceParameter(config.getQuery().getSql(), request);
        List<HashMap<String, Object>> data = getData(sql, pageIndex, config.getColumns());

        HashMap<String, Object> result = new HashMap<>();
        boolean more = data.size() > PAGING_ROW_SIZE;
        result.put("more", more);
        result.put("fields", Arrays.stream(config.getColumns()).map(i -> i.getField()).toArray());
        result.put("data", more ? data.subList(0, PAGING_ROW_SIZE) : data);
        return gson.toJson(result);
    }

    /**
     * 执行DDL
     *
     * @param cmd 指令内容
     * @return
     */
    @ResponseBody
    @PostMapping("exec/ddl")
    public void exec_ddl(@RequestParam("cmd") String cmd, HttpServletRequest request)
            throws SQLException {
        if (cmd.trim().length() == 0)
            throw new NullPointerException("命令为空");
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
