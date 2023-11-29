<#include "layout.ftl">
<@head></@head>
    <@body>
        <div class="describe">${table_describe}</div>
        <table style="width: 100%;" class="list">
            <thead id="table_head">
                <th>#</th>
                <#list table_head as head>
                    <th>${head}</th>
                </#list>
                <th>操作<a id="a-create"></a></th>
            </thead>
            <tbody id="table_body">
                <#list table_body as row>
                    <tr>
                        <td class="ln">${row?index+1}</td>
                        <#list table_head_field as field>
                            <td class="${field}">${row[field]}</td>
                        </#list>
                        <td class="operation">
                            <#list table_body_operation as op>
                                <a href="#${op.title}"
                                    onclick="dbms.callback(this,${op.event}<#list op.parameters as field>,'${field}'</#list>)">${op.title}</a>
                                <#else>
                                    -
                            </#list>
                        </td>
                    </tr>
                    <#else>
                        <tr>
                            <td colspan="${table_head_size+2}" style="text-align: center;">空</td>
                        </tr>
                </#list>
            </tbody>
        </table>
        <#if table_body_more>
            <div style="text-align:center"><a href="javascript:;"
                    onclick="dbms.more(this,'${dbms_type}','${dbms_type_qs}')">加载更多</a></div>
        </#if>

        <script>
            //创建的连接
            var create_address = "${dbms_type_create}";
            if (create_address && create_address.length > 0) {
                let ca = document.getElementById("a-create");
                ca.style.marginLeft = "0.5em";
                ca.innerText = "创建";
                ca.href = create_address;
                ca.onclick = function () {
                    dbms.popup("创建 ${dbms_type}", this.href);
                    return false;
                };
            }
        </script>
    </@body>