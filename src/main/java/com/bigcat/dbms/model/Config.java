package com.bigcat.dbms.model;

import java.util.function.Function;

public class Config {
    String[] head;
    String[] field;
    Operation[] operation;
    String sql;
    String describe;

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
}
