<!DOCTYPE html>
<html>

<head>
    <meta charset="utf-8">
    <title>DBMS - com.bigcat</title>
    <style>
        body {
            margin: 0px;
            padding: 0px;
            font-family: Helvetica Neue, Helvetica, PingFang SC, Hiragino Sans GB, Microsoft YaHei, Noto Sans CJK SC, WenQuanYi Micro Hei, Arial, sans-serif;
            -webkit-font-smoothing: antialiased;
            background: #FFFFFF;
            color: #121212;
        }

        table {
            border-collapse: collapse;
        }

        #table_head {
            position: sticky;
            top: 0px;
            z-index: 1;
            background: #EEEEEE;
        }

        th,
        td {
            border: 1px solid #AAAAAA;
            padding: 5px;
        }
    </style>
    <script src="/dbms.js"></script>
    <script src="/dbms-plugin.js"></script>
</head>

<body>
    <div style="margin: 5px;">
        <table style="width: 100%;">
            <thead id="table_head">
                <th>#</th>
                <#list table_head as head>
                    <th>${head}</th>
                </#list>
            </thead>
            <tbody id="table_body">
                <#list table_body as row>
                    <tr>
                        <td class="ln">${row?index+1}</td>
                        <#list table_head_field as field>
                            <td class="${field}">${row[field]}</td>
                        </#list>
                    </tr>
                    <#else>
                        <tr>
                            <td colspan="${table_head_size+1}" style="text-align: center;">空</td>
                        </tr>
                </#list>
            </tbody>
        </table>
        <#if table_body_more>
            <div style="text-align:center"><a href="javascript:;"
                    onclick="dbms.more(this,'${dbms_type}','${dbms_type_qs}')">加载更多</a></div>
        </#if>
    </div>
</body>

</html>