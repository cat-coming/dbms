package com.bigcat.dbms.model;

/**
 * 操作配置
 */
public class Operation {
    String name;
    String title;
    String event;
    String args;//静态参数=字符串
    String[] parameters;//动态参数=绑定字段

    public String getName() {
        return name;
    }

    public String getTitle() {
        return title;
    }

    public String getEvent() {
        return event;
    }

    public String getArgs() {
        return args;
    }

    public String[] getParameters() {
        return parameters;
    }
}
