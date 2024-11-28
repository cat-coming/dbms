package com.bigcat.dbms.model;

/**
 * 配置模型
 */
public class Config {
    //标题
    private String title;
    //自动刷新
    private final int refresh = 0;
    //帮助文档
    private String[] help;
    //列配置
    private Column[] columns;
    //功能(不需要选中，参数从url中获取的)
    private Operation[] functions;
    //操作（行内操作）
    private Operation[] operations;
    //查询
    private Query query;
    //描述，显示在表上面的
    private String describe;

    public String getTitle() {
        return title;
    }

    public int getRefresh() {
        return refresh;
    }

    public String[] getHelp() {
        return help;
    }

    public Query getQuery() {
        if (query == null)
            throw new NullPointerException(title + "查询配置为空。");
        return query;
    }

    public Operation[] getFunctions() {
        return functions;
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
}
