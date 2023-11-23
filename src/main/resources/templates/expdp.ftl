<!DOCTYPE html>
<html>

<head>
    <meta charset="utf-8">
    <title>Expdp - com.bigcat</title>
    <style>
        body {
            margin: 0px;
            padding: 0px;
            font-family: "Microsoft YaHei", Arial, sans-serif;
            -webkit-font-smoothing: antialiased;
            background: #FFFFFF;
            color: #121212;
        }

        table {
            border-collapse: collapse;
        }

        table th {
            white-space: nowrap;
        }

        th,
        td {
            border: 1px solid #AAAAAA;
            padding: 5px;
        }

        td input[type="text"] {
            width: 99%;
            border: none;
            margin: 0px;
            padding: 3px;
            font-size: 1.2em;
        }

        td input[type="text"]:focus {
            outline: none;
            border: none;
            background-color: #EEEEEE;
        }

        #do-exec {
            position: absolute;
            right: 15px;
            top: 15px;
            cursor: pointer;
            color: #0069C2;
            user-select: none;
        }

        #add-query {
            cursor: pointer;
            color: #0069C2;
            user-select: none;
        }
    </style>
    <script src="/dbms.js"></script>
    <script src="/dbms-plugin.js"></script>
    <script>
        var expdp_tablespace = "${expdp_tablespace}";
        var expdp_username = "${expdp_username}";
        var expdp_account = "${expdp_account}";
        var expdp_setting_form, table_where;
        //执行导出
        function exec_user_expdp(a) {

        }

        //新增表过滤
        function add_table_where(a) {
            //a-th-tr-thead-tbody
            let _tbody = a.parentElement.parentElement.parentElement.nextElementSibling;
            let _tr = document.createElement("tr");
            let _td_t = document.createElement("td");
            let _td_w = document.createElement("td");
            let _td_r = document.createElement("td");

            let _td_t_i = document.createElement("input");
            let _td_w_i = document.createElement("input");
            let _td_r_a = document.createElement("a");
            _td_t_i.type = "text";
            _td_w_i.type = "text";
            _td_w_i.value = "1<>1";
            _td_r_a.innerText = "移除";
            _td_r_a.href="#";
            _td_r_a.onclick = function () { del_table_where(this) };

            _td_t.append(_td_t_i);
            _td_w.append(_td_w_i);
            _td_r.append(_td_r_a);

            _tr.append(_td_t);
            _tr.append(_td_w);
            _tr.append(_td_r);

            _tbody.append(_tr);

            _td_t_i.focus();
        }

        //删除表过滤
        function del_table_where(a) {
            var r = a.parentElement.parentElement;
            var cs = r.parentElement.children.length;
            if (cs == 1) {
                r.children[0].children[0].value = "";
                r.children[1].children[0].value = "1<>1";
                r.children[0].children[0].focus();
            } else {
                r.remove();
            }
        }

    </script>
</head>

<body>
    <div style="margin: 5px;">
        <div style="padding: 5px; font-weight: bold; border-bottom: skyblue 1px double;">基本设置</div>
        <a href="javascript:;" onclick="exec_user_expdp(this)" id="do-exec">开始执行</a>
        <div style="padding: 5px;">
            <table style="width: 100%;" id="expdp-setting-form">
                <tbody>
                    <tr>
                        <th style="width: 20%;">任务名称/JOB_NAME</th>
                        <td style="width: 30%;"><input type="text"></td>
                        <th style="width: 20%;">分段数量/PARALLEL</th>
                        <td style="width: 30%;"><input type="text"></td>
                    </tr>
                    <tr>
                        <th style="width: 20%;">表空间/TABLESPACES</th>
                        <td style="width: 30%;"><input type="text"></td>
                        <th style="width: 20%;">架构/SCHEMAS</th>
                        <td style="width: 30%;"><input type="text"></td>
                    </tr>
                    <tr>
                        <th style="width: 20%;">内容/CONTENT</th>
                        <td style="width: 30%;">
                            <input type="radio" name="CONTENT" checked>ALL
                            <input type="radio" name="CONTENT">DATA(数据行)
                            <input type="radio" name="CONTENT">METADATA(元数据)
                        </td>
                        <th style="width: 20%;">版本/VERSION</th>
                        <td style="width: 30%;"><input type="text" placeholder="11.2|12.2|18.x|19.x"></td>
                    </tr>
                    <tr>
                        <th style="width: 20%;">计算估值/ESTIMATE</th>
                        <td style="width: 30%;">
                            <input type="radio" name="ESTIMATE" checked>BLOCKS(块)
                            <input type="radio" name="ESTIMATE">STATISTICS(统计)
                        </td>
                        <th style="width: 20%;">仅计算/ESTIMATE_ONLY</th>
                        <td style="width: 30%;"><input type="checkbox">不导出</td>
                    </tr>
                    <tr>
                        <th>目录/DIRECTORY</th>
                        <td colspan="3"><input type="text"></td>
                    </tr>
                    <tr>
                        <th>文件/DUMPFILE</th>
                        <td colspan="3"><input type="text"></td>
                    </tr>
                    <tr>
                        <th>日志/LOGFILE</th>
                        <td colspan="3"><input type="text"></td>
                    </tr>
                </tbody>
                <tbody style="display: none;">
                    <tr>
                        <th>排除/EXCLUDE</th>
                        <td colspan="3"><input type="text"></td>
                    </tr>
                    <tr>
                        <th>包含/INCLUDE</th>
                        <td colspan="3"><input type="text"></td>
                    </tr>
                    <tr>
                        <th>查询/QUERY</th>
                        <td colspan="3"><input type="text"></td>
                    </tr>
                    <tr>
                        <th>表名/TABLES</th>
                        <td colspan="3"><input type="text"></td>
                    </tr>
                </tbody>
                <!--这里不要插标签，否则下面的高级设置会出问题-->
                <tfoot>
                    <tr>
                        <td colspan="4" style="text-align: center;"><a href="javascipt:;"
                                onclick="var x=this.parentElement.parentElement.parentElement;x.previousElementSibling.style.removeProperty('display');x.remove();">高级设置</a>
                        </td>
                    </tr>
                </tfoot>
            </table>
        </div>
    </div>
    <div style="margin: 5px;">
        <div style="padding: 15px 5px 5px 5px; font-weight: bold; border-bottom: skyblue 1px double;">数据过滤</div>
        <div style="padding: 5px;">
            <table style="width: 100%;">
                <thead>
                    <tr>
                        <th style="width: 30%;">表名称</th>
                        <th>过滤条件</th>
                        <th style="width: 30px;"><a href="javascript:;" onclick="add_table_where(this)"
                                id="add-query">添加</a></th>
                    </tr>
                </thead>
                <tbody id="table_where">
                    <tr>
                        <td><input type="text"></td>
                        <td><input type="text" value="1<>1"></td>
                        <td><a href="#" onclick="del_table_where(this)">移除</a></td>
                    </tr>
                    <tr>
                        <td><input type="text"></td>
                        <td><input type="text" value="1<>1"></td>
                        <td><a href="#" onclick="del_table_where(this)">移除</a></td>
                    </tr>
                    <tr>
                        <td><input type="text"></td>
                        <td><input type="text" value="1<>1"></td>
                        <td><a href="#" onclick="del_table_where(this)">移除</a></td>
                    </tr>
                    <tr>
                        <td><input type="text"></td>
                        <td><input type="text" value="1<>1"></td>
                        <td><a href="#" onclick="del_table_where(this)">移除</a></td>
                    </tr>
                    <tr>
                        <td><input type="text"></td>
                        <td><input type="text" value="1<>1"></td>
                        <td><a href="#" onclick="del_table_where(this)">移除</a></td>
                    </tr>
                </tbody>
            </table>
        </div>
    </div>
</body>

</html>