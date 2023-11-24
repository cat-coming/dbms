<#include "layout.ftl">
<@head>
</@head>
    <@body>
        <table style="width: 100%;">
            <tr>
                <th style="width: 200px;">ITEM</th>
                <th>VALUE</th>
            </tr>
            <tr>
                <th>url</th>
                <td>${url}</td>
            </tr>
            <tr>
                <th>driver</th>
                <td>${driver}</td>
            </tr>
            <tr>
                <th>username</th>
                <td>${username}</td>
            </tr>
            <tr>
                <th>password</th>
                <td>${password}</td>
            </tr>
            <tr>
                <th>backup</th>
                <td>${backup}</td>
            </tr>
            <tr>
                <th>默认分页行数</th>
                <td>${paging_row_size}</td>
            </tr>
            <tr>
                <th>&nbsp;</th>
                <td>
                    <button type="button" onclick="dbms.test(this)">测试连接</button>
                    &nbsp;
                    <button type="button" onclick="dbms.refresh_config(this)">刷新配置</button>
                </td>
            </tr>
        </table>
    </@body>