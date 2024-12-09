<#include "layout.ftl">
    <@head>
        <script>
            var table_title = "${table_title}";
        </script>
    </@head>
    <@body>
        <div class="describe">${table_describe}
            <#list dbms_type_help as help><a href='${help?split("#")[0]}' target="_blank">${help?split("#")[1]}</a></#list>
            <!--页面操作-->
            <div class="function">
                <#list dbms_type_function as op>
                    <a href="#${op.title}" onclick="dbms.callback(this,${op.event},'${op.args}'<#list op.parameters as dp>,'${dp}'</#list>)">${op.title}</a></#list>
            </div>
        </div>
        <table style="width: 100%;" class="list">
            <thead id="table_head">
                <th>#</th>
                <#list table_columns as column>
                    <th>${column["title"]}</th>
                </#list>
                <th>操作
                    <a id="a-create"></a>
                </th>
            </thead>
            <tbody id="table_body">
                <#list table_body as row>
                    <tr>
                        <td class="ln">${row?index+1}</td>
                        <#list table_columns as column>
                        <td class="${column.field}"<#if column.highlight != null && row[column.field] == column.highlight>style="color:red"</#if>>${row[column.field]}</td>
                        </#list>
                        <td class="operation">
                            <#list table_body_operation as op>
                                <a href="#${op.title}" onclick="dbms.callback(this,${op.event},'${op.args}'<#list op.parameters as dp>,'${dp}'</#list>)">${op.title}</a>
                                <#else>
                                    -
                            </#list>
                        </td>
                    </tr>
                    <#else>
                        <tr>
                            <td colspan="${table_columns_size+2}" style="text-align: center;">空</td>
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
        <script>
            //配置了创建地址的，在操作后面添加创建的按钮
            let create_address = "${dbms_type_create}";
            if (create_address && create_address.length > 0) {
                let ca = document.getElementById("a-create");
                ca.style.marginLeft = "0.5em";
                ca.innerText = "创建";
                ca.href = create_address;
                ca.onclick = function() {
                    dbms.popup("创建 ${dbms_type}", this.href);
                    return false;
                };
            }
            //配置了页面刷新的才刷，低于5秒不刷
            let page_refresh = ${page_refresh};
            if(page_refresh >= 5){
                setTimeout(function(){ location.reload() }, page_refresh * 1000);
            }
        </script>
    </@body>