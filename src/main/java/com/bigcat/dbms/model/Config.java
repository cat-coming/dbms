package com.bigcat.dbms.model;

/**
 * 配置模型
 */
public class Config {
    //标题
    String title;
    //帮助文档
    String help;
    String[] head;
    String[] field;
    Operation[] operation;
    String sql;
    String describe;
    //创建地址
    String create;

    public String getTitle() {
        return title;
    }

    public String getHelp() {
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
