package com.bigcat.dbms.model;

/**
 * 配置模型
 */
public class Config {
    //标题
    private String title;
    //帮助文档
    private String[] help;
    //列配置
    private Column[] columns;
    //操作
    private Operation[] operations;
    //查询
    private Query query;
    //描述，显示在表上面的
    private String describe;
    //创建地址
    private String create;

    public String getTitle() {
        return title;
    }

    public String[] getHelp() {
        return help;
    }

    public Query getQuery() {
        if (query == null)
            throw new NullPointerException(title + "查询配置为空。");
        return query;
    }

    public Column[] getColumns() {
        return columns;
    }

    public Operation[] getOperations() {
        return operations;
    }

    public String getDescribe() {
        return describe;
    }

    public String getCreate() {
        return create;
    }
}
