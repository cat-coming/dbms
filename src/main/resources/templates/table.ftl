<!DOCTYPE html>
<html>

<head>
    <meta charset="utf-8">
    <title>DBMS - com.bigcat</title>
    <link rel="stylesheet" href="/default.css">
    <script src="/dbms.js"></script>
    <script src="/dbms-plugin.js"></script>
</head>

<body>
    <div class="describe">${table_describe}
        <#list dbms_type_help as help><a href='${help?split("#")[0]}' target="_blank">${help?split("#")[1]}</a></#list>
        <!--页面操作-->
        <div class="function">
            <#list dbms_type_function as op>
                <a href="#${op.title}" onclick="dbms.callback(this,${op.event},'${op.args}'<#list op.parameters as dp>,'${dp}'</#list>)">${op.title}</a></#list>
        </div>
    </div>
    <div style="margin: 5px;">
        <table style="width: 100%;" class="list">
            <thead id="table_head">
                <th>#</th>
                <#list table_columns as column>
                    <th>${column["title"]}</th>
                </#list>
            </thead>
            <tbody id="table_body">
                <#list table_body as row>
                    <tr>
                        <td class="ln">${row?index+1}</td>
                        <#list table_columns as column>
                            <td class="${column.field}">${row[column.field]}</td>
                        </#list>
                    </tr>
                    <#else>
                        <tr>
                            <td colspan="${table_columns_size+1}" style="text-align: center;">空</td>
                        </tr>
                </#list>
            </tbody>
        </table>
        <div style="text-align:center; margin: 5px;">
            <label>共 ${rows_total} 行</label>
            <#if table_body_more>
                <a href="javascript:;" onclick="dbms.more(this,'${dbms_type}')">加载更多</a>
            </#if>
        </div>
    </div>
</body>

</html>