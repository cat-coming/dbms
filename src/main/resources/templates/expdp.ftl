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

        input[type="text"]:invalid {
            background-color: lightpink;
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

        input[type="button"] {
            margin-left: 5px;
        }
    </style>
    <script src="/dbms.js"></script>
    <script src="/dbms-plugin.js"></script>
    <script>
        var expdp_tablespace = "${expdp_tablespace}";
        var expdp_schemas = "${expdp_schemas}";
        //导出要用的账号密码
        var expdp_account = "${expdp_account}";
        var expdp_password = "${expdp_password}";
        var expdp_setting_form, table_where;
        //预览导出
        function preview_expdp(a) {
            //收集参数
            let cmd = ["EXPDP", expdp_account + "/" + expdp_password + "@ORCL"];
            get_text_value("JOB_NAME", cmd, false);
            get_int_value("PARALLEL", cmd, 1, false);
            //导架构
            if (!get_text_value("SCHEMAS", cmd, true)) return;
            get_radio_value("CONTENT", cmd);
            get_text_value("VERSION", cmd, false);
            get_radio_value("ESTIMATE", cmd);
            if (document.getElementById("V_ESTIMATE_ONLY").checked) {
                cmd.push("ESTIMATE_ONLY=Y");
            } else {
                //仅用于评估的作业不支持转储文件
                get_int_value("FILESIZE", cmd, 1, false, "MB");
                let add_u_dmp = cmd[cmd.length - 1].indexOf("FILESIZE") > -1 ? "%U.DMP" : ".DMP";
                if (!get_text_value("DIRECTORY", cmd, true)) return;
                if (!get_text_value("DUMPFILE", cmd, true, add_u_dmp)) return;
                if (!get_text_value("LOGFILE", cmd, true, ".LOG")) return;
            }
            //高级
            get_text_value("EXCLUDE", cmd, false);
            get_text_value("INCLUDE", cmd, false);
            get_text_value("QUERY", cmd, false);
            get_text_value("TABLES", cmd, false);

            //覆盖同名文件（不允许）
            cmd.push("REUSE_DUMPFILES=N");

            document.getElementById("preview_expdp_cmd").value = cmd.join(" ");
            document.getElementById("preview_expdp_dialog").showModal();
        }
        //获取文本值，必填阻止
        function get_text_value(name, cmd, need, suffix) {
            let el = document.getElementById("V_" + name);
            let elv = el.value;
            if (elv.length > 0) {
                cmd.push(name + "=" + elv + (suffix || ""));
                return true;
            }
            else if (need) {
                el.focus();
                return false
            }
            else
                return true;
        }
        //获取int值，必填阻止
        function get_int_value(name, cmd, min, need, suffix) {
            let el = document.getElementById("V_" + name);
            let elv = el.value;
            if (elv.length > 0 && parseInt(elv) > min) {
                cmd.push(name + "=" + parseInt(elv) + "" + (suffix || ""));
                return true;
            }
            else if (need) {
                el.focus();
                return false
            }
            else
                return true;
        }
        //获取选项值
        function get_radio_value(name, cmd) {
            let contentList = document.getElementsByName("CONTENT");
            for (let index = 1; index < contentList.length; index++) {
                const element = contentList[index];
                if (element.checked) {
                    cmd.push("CONTENT=" + element.value);
                    break;
                }
            }
        }

        //执行导出
        function exec_expdp(a) {
            let cmdArea = document.getElementById("preview_expdp_cmd");
            let filterArea = document.getElementById("preview_expdp_filter");
            if (cmdArea.value.length == 0)
                cmdArea.focus();
            a.disabled = true;
            dbms.ajax({
                url: "/expdp/exec",
                method: "post",
                data: {
                    cmd: cmdArea.value,
                    filter: filterArea.value
                },
                success: function () {
                    //任务创建成功，跳转到数据泵界面
                    alert("导出任务已提交，确认后跳转到任务界面");
                    var d = top.dbms || dbms;
                    d.jump("/dbms/datapump-jobs");
                },
                complete: function () {
                    a.removeAttribute("disabled");
                }
            });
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
            _td_r_a.href = "#";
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
        //初始化
        function body_load() {
            let dt = new Date().toISOString().substr(0, 10).replaceAll('-', '');
            document.getElementById("V_JOB_NAME").value = [expdp_schemas, "EXPDP", dt].join("_");
            document.getElementById("V_TABLESPACES").value = expdp_tablespace;
            document.getElementById("V_SCHEMAS").value = expdp_schemas;
            let dmp_name = [expdp_tablespace, expdp_schemas, dt].join("-");
            document.getElementById("V_DUMPFILE").value = dmp_name;
            document.getElementById("V_LOGFILE").value = dmp_name;
        }
        //弹出导入表输入框
        function impdp_table() {
            //展示一个富文本框
            document.getElementById("input_table_dialog").showModal();
        }
        //格式化，将都好分隔的 换行
        function impdp_text_format(ta) {
            let text = ta.value;
            if (text.indexOf(",")) {
                ta.value = text.split(",").join("\n");
            }
        }
        //填充下面的列表，关闭弹窗
        function impdp_table_ok(ta) {
            document.getElementById("input_table_dialog").close();
        }
    </script>
</head>

<body onload="body_load()">
    <div style="margin: 5px;">
        <div style="padding: 5px; font-weight: bold; border-bottom: skyblue 1px double;">基本设置(<label
                style="color: red;">各项值切勿包含空格或特殊字符</label>)
            <a href="https://docs.oracle.com/en/database/oracle/oracle-database/19/sutil/oracle-data-pump-export-utility.html"
                target="_blank">help</a></div>
        <a href="javascript:;" onclick="preview_expdp(this)" id="do-exec">预览导出</a>
        <div style="padding: 5px;">
            <table style="width: 100%;" id="expdp-setting-form">
                <tbody>
                    <tr>
                        <th style="width: 20%;">任务名称/JOB_NAME</th>
                        <td style="width: 30%;"><input type="text" id="V_JOB_NAME"></td>
                        <th style="width: 20%;">多线程/PARALLEL</th>
                        <td style="width: 30%;"><input type="text" id="V_PARALLEL" placeholder="默认1，最大CPU核心数"
                                pattern="^[1-9]\d*$"></td>
                    </tr>
                    <!--导出全部（工具不提供），表空间或架构只能选其一-->
                    <tr>
                        <th style="color:red;">表空间/TABLESPACES</th>
                        <td><input type="text" id="V_TABLESPACES" readonly></td>
                        <th style="color:red;">架构/SCHEMAS</th>
                        <td><input type="text" id="V_SCHEMAS" readonly></td>
                    </tr>
                    <tr>
                        <th>内容/CONTENT</th>
                        <td>
                            <input type="radio" id="V_CONTENT_ALL" name="CONTENT" checked value="ALL">ALL
                            <input type="radio" id="V_CONTENT_DATA" name="CONTENT" value="DATA">DATA(数据行)
                            <input type="radio" id="V_CONTENT_METADATA" name="CONTENT" value="METADATA">METADATA(元数据)
                        </td>
                        <th>版本/VERSION</th>
                        <td><input type="text" id="V_VERSION" placeholder="11.2|12.2|18.x|19.x" pattern="^[12]\d\.\d+$">
                        </td>
                    </tr>
                    <tr>
                        <th>计算估值/ESTIMATE</th>
                        <td>
                            <input type="radio" id="V_ESTIMATE_BLOCKS" name="ESTIMATE" checked value="BLOCKS">BLOCKS(块)
                            <input type="radio" id="V_ESTIMATE_STATISTICS" name="ESTIMATE"
                                value="STATISTICS">STATISTICS(统计)
                        </td>
                        <th>仅评估/ESTIMATE_ONLY</th>
                        <td><input type="checkbox" id="V_ESTIMATE_ONLY">不导出</td>
                    </tr>
                    <tr>
                        <th style="color:red;">目录/DIRECTORY</th>
                        <td><input type="text" id="V_DIRECTORY" value="data_pump_dir"></td>
                        <th>文件大小/FILESIZE(MB)</th>
                        <td><input type="text" id="V_FILESIZE" placeholder="1~1024" pattern="^[1-9]\d{1,3}}$">
                        </td>
                    </tr>
                    <tr>
                        <th style="color:red;">文件/DUMPFILE</th>
                        <td colspan="3"><input type="text" id="V_DUMPFILE"></td>
                    </tr>
                    <tr>
                        <th style="color:red;">日志/LOGFILE</th>
                        <td colspan="3"><input type="text" id="V_LOGFILE"></td>
                    </tr>
                </tbody>
                <!--https://www.cnblogs.com/farmer-y/p/6531357.html-->
                <tbody style="display: none;">
                    <tr>
                        <th>排除/EXCLUDE</th>
                        <td colspan="3"><input type="text" id="V_EXCLUDE"
                                placeholder="[object_type]:[name_clause],SEQUENCE,PACKAGE,FUNCTION"></td>
                    </tr>
                    <tr>
                        <th>包含/INCLUDE</th>
                        <td colspan="3"><input type="text" id="V_INCLUDE" placeholder="TABLES,VIEWS"></td>
                    </tr>
                    <tr>
                        <th>查询/QUERY</th>
                        <td colspan="3"><input type="text" id="V_QUERY" placeholder=""></td>
                    </tr>
                    <tr>
                        <th>表名/TABLES</th>
                        <td colspan="3"><input type="text" id="V_TABLES" placeholder="USER_ID,SYSTEM_LOG"></td>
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
                        <th style="width: 30%;">表名称(<a href="#" onclick="impdp_table(this)">导入</a>)</th>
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
    <dialog id="input_table_dialog">
        <div>输入或粘贴表名</div>
        <div><textarea id="input_table_textarea" style="width: 300px; height: 150px;resize:none;"
                onblur="impdp_text_format(this)" placeholder="每行一个/一行逗号分隔"></textarea></div>
        <div style="text-align: right;"><input type="button" value="确定" onclick="impdp_table_ok(this)">&nbsp;<input
                type="button" value="取消" onclick="document.getElementById('input_table_dialog').close()"></div>
    </dialog>
    <dialog id="preview_expdp_dialog">
        <div>导出命令</div>
        <div><textarea id="preview_expdp_cmd" style="width: 500px; height: 100px;resize:none;"></textarea></div>
        <div>过滤表</div>
        <div><textarea id="preview_expdp_filter" style="width: 500px; height: 150px;resize:none;"></textarea></div>
        <div style="text-align: right;">
            <input type="button" value="确定" onclick="exec_expdp(this)">
            <input type="button" value="取消" onclick="document.getElementById('preview_expdp_dialog').close()">
        </div>
    </dialog>
</body>

</html>