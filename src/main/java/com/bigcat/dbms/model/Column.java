package com.bigcat.dbms.model;

/**
 * 列配置
 */
public class Column {
    String title;
    String field;
    String highlight;//突出显示
    String hlColor;//突出颜色（目前没用，全部red显示的）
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

    public String getHighlight() {
        return highlight;
    }
}
