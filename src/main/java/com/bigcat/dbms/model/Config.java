package com.bigcat.dbms.model;

/**
 * 配置模型
 */
public class Config {
    //标题
    String title;
    //帮助文档
    String[] help;
    //表头
    String[] head;
    //字段，与表头保持一致
    String[] field;
    //操作
    Operation[] operation;
    //查询SQL
    String sql;
    //描述，显示在表上面的
    String describe;
    //创建地址
    String create;

    public String getTitle() {
        return title;
    }

    public String[] getHelp() {
        return help;
    }

    public String[] getHead() {
        return head;
    }

    public String[] getField() {
        return field;
    }

    public Operation[] getOperation() {
        return operation;
    }

    public String getSql() {
        return sql;
    }

    public String getDescribe() {
        return describe;
    }

    public String getCreate() {
        return create;
    }
}
