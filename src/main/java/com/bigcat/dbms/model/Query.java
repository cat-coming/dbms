package com.bigcat.dbms.model;

/**
 * 查询配置
 */
public class Query {
    String select = "*";
    String from;
    String where;//TODO 下一个版本改成数组，长度1=固定，长度2=请求参数过滤（从请求参数中替换占位符）
    String order;

    public String getSql() {
        StringBuffer sql = new StringBuffer();
        sql.append("SELECT " + select);
        sql.append(" FROM " + from);
        if (where != null && where.length() > 0)
            sql.append(" WHERE " + where);
        if (order != null && order.length() > 0)
            sql.append(" ORDER BY " + order);
        return sql.toString();
    }
}
