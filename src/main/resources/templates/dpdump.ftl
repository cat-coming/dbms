<#include "layout.ftl">
    <@head>
        <style>
            .describe {
                color: #777777;
                padding: 5px;
            }

            .operation {
                text-align: center;
                white-space: nowrap;
            }

            .operation a:hover {
                color: #ff00ff;
            }

            #table_head {
                position: sticky;
                top: 0px;
                z-index: 2;
                background: #EEEEEE;
            }
        </style>
    </@head>

    <@body>
        <div class="describe">目录${directory}下的所有文件</div>
        <table style="width: 100%;">
            <thead id="table_head">
                <th>#</th>
                <th>文件名</th>
                <th>修改时间</th>
                <th>文件大小(M)</th>
                <th style="width:100px; text-align:center;">操作</th>
            </thead>
            <tbody id="table_body">
                <#list fileList as file>
                    <tr>
                        <td class="ln">${file?index+1}</td>
                        <td>${file.NAME}</td>
                        <td>${file.UPDATE_TIME}</td>
                        <td>${file.FILE_SIZE}</td>
                        <td style="text-align: center;">
                            <a href="/dpdump/download/${file.NAME}" onclick="return config('确定要下载吗？')">下载</a>
                            <a href="/dpdump/delete/${file.NAME}" onclick="return config('确定要删除吗？')">删除</a>
                        </td>
                        </td>
                    </tr>
                    <#else>
                        <tr>
                            <td colspan="5" style="text-align: center;">空</td>
                        </tr>
                </#list>
            </tbody>
        </table>
    </@body>