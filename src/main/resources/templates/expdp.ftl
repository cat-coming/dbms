<!DOCTYPE html>
<html>

<head>
    <meta charset="utf-8">
    <title>Expdp - com.bigcat</title>
    <link rel="stylesheet" href="/default.css">
    <script src="/dbms.js"></script>
    <script src="/dbms-plugin.js"></script>
    <script>
        var expdp_tablespace = "${expdp_tablespace}";
        var expdp_schemas = "${expdp_schemas}";
        //导出要用的账号密码
        var expdp_account = "${expdp_account}";
        var expdp_password = "${expdp_password}";
        //预览导出 estimate_only=true 仅评估
        function preview_expdp(estimate_only) {
            //收集参数
            let cmd = ["EXPDP", expdp_account + "/" + expdp_password + "@ORCL"];
            get_text_value("JOB_NAME", cmd, false);
            //线程数
            get_int_value("PARALLEL", cmd, 1, false);
            //导出模式
            let em = document.getElementsByName("ExportModes");
            for (let index = 0; index < em.length; index++) {
                const element = em[index];
                if (element.checked) {
                    switch (element.value) {
                        case "TABLE":
                        case "SCHEMA":
                        case "TABLESPACE":
                            {
                                if (!get_text_value(element.value + "S", cmd, true)) return;
                                if (estimate_only) {
                                    cmd.push("ESTIMATE_ONLY=Y");
                                } else {
                                    get_int_value("FILESIZE", cmd, 1, false, "MB");
                                    let add_u_dmp = cmd[cmd.length - 1].indexOf("FILESIZE") > -1 ? "%U.DMP" : ".DMP";
                                    if (!get_text_value("DIRECTORY", cmd, true)) return;
                                    if (!get_text_value("DUMPFILE", cmd, true, add_u_dmp)) return;
                                    if (!get_text_value("LOGFILE", cmd, true, "E.LOG")) return;
                                    //排除
                                    get_text_value("EXCLUDE", cmd, false);
                                    //包含
                                    get_text_value("INCLUDE", cmd, false);
                                    //过滤
                                    get_text_value("QUERY", cmd, false);
                                }
                                break
                            }
                        default:
                            {
                                alert("暂不支持的导出模式：" + element.value);
                                return;
                            }
                    }
                }
            }
            //内容（全部/数据行/元数据）
            get_radio_value("CONTENT", cmd);
            //评估方式（块，统计）
            get_radio_value("ESTIMATE", cmd);
            //版本
            get_text_value("VERSION", cmd, false);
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
            } else if (need) {
                el.focus();
                return false
            } else
                return true;
        }
        //获取int值，必填阻止
        function get_int_value(name, cmd, min, need, suffix) {
            let el = document.getElementById("V_" + name);
            let elv = el.value;
            if (elv.length > 0 && parseInt(elv) > min) {
                cmd.push(name + "=" + parseInt(elv) + "" + (suffix || ""));
                return true;
            } else if (need) {
                el.focus();
                return false
            } else
                return true;
        }
        //获取选项值
        function get_radio_value(name, cmd) {
            let contentList = document.getElementsByName(name);
            //如果选中的是第一个，则忽略（默认值）
            for (let index = 1; index < contentList.length; index++) {
                const element = contentList[index];
                if (element.checked) {
                    cmd.push(name + "=" + element.value);
                    break;
                }
            }
        }
        //执行导出
        function exec_expdp(a) {
            let cmdArea = document.getElementById("preview_expdp_cmd");
            if (cmdArea.value.length == 0)
                cmdArea.focus();
            a.disabled = true;
            dbms.ajax({
                url: "/expdp/exec",
                method: "post",
                data: {
                    cmd: cmdArea.value
                },
                success: function() {
                    //任务创建成功，跳转到数据泵界面
                    if (confirm("导出任务已提交，确认后跳转到任务界面")) {
                        var d = top.dbms || dbms;
                        d.jump("/dbms/datapump-jobs");
                    } else {
                        document.getElementById('preview_expdp_dialog').close();
                    }
                },
                complete: function() {
                    a.removeAttribute("disabled");
                }
            });
        }
        //初始化
        function body_load() {
            let dt = new Date().toISOString().substr(2, 8).replaceAll('-', '');
            document.getElementById("V_JOB_NAME").value = [expdp_schemas, "EXPDP", dt].join("_");
            document.getElementById("V_TABLESPACES").value = expdp_tablespace;
            document.getElementById("V_SCHEMAS").value = expdp_schemas;
            let dmp_name = [expdp_tablespace, expdp_schemas, dt].join("-");
            document.getElementById("V_DUMPFILE").value = dmp_name;
            document.getElementById("V_LOGFILE").value = dmp_name;
        }
        //导入表名转query
        function impdp_copy_query() {
            let query_table = window.prompt("导出过滤表名称，逗号分隔", "");
            if (query_table != null && query_table.length > 0) {
                let qts = query_table.split(",");
                let query_value_array = [];
                let schemas_text = document.getElementById("V_SCHEMAS").value;
                for (let index = 0; index < qts.length; index++) {
                    const name = qts[index];
                    if (name.length > 0) {
                        query_value_array.push(schemas_text + "." + name + ":\\\"WHERE 1=2\\\"")
                    }
                }
                if (query_value_array.length > 0)
                    document.getElementById("V_QUERY").value = query_value_array.join(",");
            }
        }
    </script>
</head>

<body onload="body_load()">
    <div style="margin: 5px;">
        <div style="padding: 5px;">官方文档：
            <a href="https://docs.oracle.com/en/database/oracle/oracle-database/19/sutil/oracle-data-pump-export-utility.html" target="_blank">https://docs.oracle.com/en/database/oracle/oracle-database/19/sutil/oracle-data-pump-export-utility.html</a></div>
        <div style="padding: 5px;">
            <table style="width: 100%;" id="expdp-setting-form">
                <tbody>
                    <tr>
                        <th style="width: 20%;">任务名称/JOB_NAME</th>
                        <td style="width: 30%;"><input type="text" id="V_JOB_NAME" maxlength="30" /></td>
                        <th style="width: 20%;">多线程/PARALLEL</th>
                        <td style="width: 30%;"><input type="text" id="V_PARALLEL" placeholder="默认1，最大CPU核心数" pattern="^[1-9]\d{0,1}$" /></td>
                    </tr>
                    <tr>
                        <th>转储模式/ExportModes</th>
                        <td colspan="3">
                            <input type="hidden" id="V_FULL" value="Y" /></label>
                            <input type="radio" id="ExportModes_FULL" name="ExportModes" value="FULL" disabled/>
                            <label for="ExportModes_FULL">Full(全库)
                            <input type="radio" id="ExportModes_TABLESPACE" name="ExportModes" value="TABLESPACE" disabled/>
                            <label for="ExportModes_TABLESPACE">Tablespace (表空间)</label>
                            <input type="radio" id="ExportModes_SCHEMA" name="ExportModes" value="SCHEMA" checked/>
                            <label for="ExportModes_SCHEMA">Schema(架构)</label>
                            <input type="radio" id="ExportModes_TABLE" name="ExportModes" value="TABLE" disabled/>
                            <label for="ExportModes_TABLE">Table(表)</label>
                            <input type="radio" id="ExportModes_TRANSPORTABLE" name="ExportModes" value="TRANSPORTABLE" disabled/>
                            <label for="ExportModes_TRANSPORTABLE">Transportable(转储)</label>
                        </td>
                    </tr>
                    <tr>
                        <th>表空间/TABLESPACES</th>
                        <td><input type="text" id="V_TABLESPACES" maxlength="30" /></td>
                        <th>架构/SCHEMAS</th>
                        <td><input type="text" id="V_SCHEMAS" maxlength="30" /></td>
                    </tr>
                    <tr>
                        <th>表名/TABLES</th>
                        <td><input type="text" id="V_TABLES" placeholder="USER_ID,SYSTEM_LOG" maxlength="512" /></td>
                        <th>内容/CONTENT</th>
                        <td>
                            <input type="radio" id="V_CONTENT_ALL" name="CONTENT" checked value="ALL" />ALL
                            <input type="radio" id="V_CONTENT_DATA" name="CONTENT" value="DATA" />DATA(数据行)
                            <input type="radio" id="V_CONTENT_METADATA" name="CONTENT" value="METADATA" />METADATA(元数据)
                        </td>
                    </tr>
                    <tr>
                        <th>计算估值/ESTIMATE</th>
                        <td>
                            <input type="radio" id="V_ESTIMATE_BLOCKS" name="ESTIMATE" checked value="BLOCKS" />BLOCKS(块)
                            <input type="radio" id="V_ESTIMATE_STATISTICS" name="ESTIMATE" value="STATISTICS" />STATISTICS(统计)
                        </td>
                        <th>版本/VERSION</th>
                        <td><input type="text" id="V_VERSION" placeholder="11.2|12.2|18.x|19.x" pattern="^[12]\d\.\d+$" />
                        </td>
                    </tr>
                    <tr>
                        <th>目录/DIRECTORY</th>
                        <td><input type="text" id="V_DIRECTORY" value="data_pump_dir" maxlength="30" /></td>
                        <th>文件大小/FILESIZE(MB)</th>
                        <td><input type="text" id="V_FILESIZE" placeholder="1~1024" pattern="^[1-9]\d{1,3}}$" />
                        </td>
                    </tr>
                    <tr>
                        <th>文件/DUMPFILE</th>
                        <td><input type="text" id="V_DUMPFILE" maxlength="30" /></td>
                        <th>日志/LOGFILE</th>
                        <td><input type="text" id="V_LOGFILE" maxlength="30" /></td>
                    </tr>
                    <!--https://www.cnblogs.com/farmer-y/p/6531357.html-->
                    <tr>
                        <th>排除/EXCLUDE</th>
                        <td colspan="3"><input type="text" id="V_EXCLUDE" placeholder="[object_type]:[name_clause],SEQUENCE,PACKAGE,FUNCTION,TABLE:\&quot;LIKE '%_R'\&quot;,INDEX:\&quot;IN ('IX1','IX2')\&quot;" maxlength="512" /></td>
                    </tr>
                    <tr>
                        <th>包含/INCLUDE</th>
                        <td colspan="3"><input type="text" id="V_INCLUDE" placeholder="INDEX,VIEW,TABLE,LOB,FUNCTION,PROCEDURE,SEQUENCE,TRIGGER" maxlength="512" /></td>
                    </tr>
                    <tr>
                        <th>过滤/QUERY <a href="javascript:impdp_copy_query();">导入</a></th>
                        <td colspan="3"><input type="text" id="V_QUERY" placeholder="TN1:\&quot;WHERE 1=2\&quot;,TN2:\&quot;WHERE 1=2\&quot;" maxlength="512" /></td>
                    </tr>
                </tbody>
            </table>
        </div>
        <div style="text-align: center;">
            <button type="button" onclick="preview_expdp(true)" id="do-estimate">任务评估</button>
            <button type="button" onclick="preview_expdp(false)" id="do-exec">预览导出</button>
        </div>
    </div>
    <div style="color:#AAAAAA;font-style: italic;">
        <ol>
            <li>所有项的值不能包含空格，多线程和文件大小只能需规范数值。</li>
            <li>文件和日志只需要输入名称，会自动添加后缀.dbf和.log。</li>
            <li>导出时会使用UNDO表空间，导出的数据较大时需关注。切勿同时执行多个导出任务。</li>
            <li>转储模式为ESTIMATE_ONLY(仅评估)时不收集转储文件参数（互斥）。</li>
            <li>该功能只支持架构导出，其他模式仅供参考。了解更多请查阅官方文档。</li>
            <li>特殊的标识符需要使用双引号包含，双引号和小于号前需要加转义符反斜杠(与命令行区分)，可在预览界面手动添加。</li>
            <li>排除/EXCLUDE 和 包含/INCLUDE 的参数内容请勿冲突。</li>
            <li>命令长度不能过长（受限于操作系统8191个字符），因此过滤规则不能配置太多。超过时请使用参数文件PARFILE。</li>
            <li>db_link有版本限制，一般只在2个版本内可用，比如10G无法连19C，中间隔了12、18。</li>
            <li>不同版本迁移会有数据丢失，11g中限制表名长度了，高版本的长表就无法导入。</li>
        </ol>
    </div>
    <dialog id="preview_expdp_dialog">
        <div style="padding: 3px;">预览命令</div>
        <div><textarea id="preview_expdp_cmd" style="width: 500px; height: 200px;resize:none;"></textarea></div>
        <div style="text-align: right;">
            <button type="button" onclick="exec_expdp(this)">确定</button>
            <button type="button" onclick="document.getElementById('preview_expdp_dialog').close()">取消</button>
        </div>
    </dialog>
</body>

</html>