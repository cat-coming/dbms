package com.bigcat.dbms.model;

public class Operation {
    String name;
    String title;
    String event;
    String[] parameters;//绑定字段

    public String getName() {
        return name;
    }

    public String getTitle() {
        return title;
    }

    public String getEvent() {
        return event;
    }

    public String[] getParameters() {
        return parameters;
    }
}
