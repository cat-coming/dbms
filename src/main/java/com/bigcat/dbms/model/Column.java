package com.bigcat.dbms.model;

public class Column {
    String title;
    String field;
    String dataType = "VARCHAR2";//VARCHAR2,NUMBER,DATE
    String width = "auto";//auto或具体值

    public String getTitle() {
        return title;
    }

    public String getField() {
        return field;
    }

    public String getWidth() {
        return width;
    }
}
