<!DOCTYPE html>
<html>

<head>
    <meta charset="utf-8">
    <title>创建表空间</title>
    <link rel="stylesheet" href="/default.css">
    <script src="/dbms.js"></script>
    <script src="/dbms-plugin.js"></script>
    <script>
        var ddl = ["CREATE {空间类型}", //是以多个文件的方式还是以大文件的方式创建
            "TABLESPACE {空间名称}",
            "DATAFILE '{数据文件}.dbf'",
            "SIZE {初始大小}M",
            "AUTOEXTEND ON NEXT 1024M", //自动扩展、每次
            //"MAXSIZE 20480M",//数据文件最大值
            "LOGGING", //写日志
            "EXTENT MANAGEMENT LOCAL", //区管理本地化
            "SEGMENT SPACE MANAGEMENT AUTO" //自动管理段空间
        ];

        var v = {
            "空间名称": "空间名称",
            "空间类型": "SMALLFILE",
            "数据文件": "数据文件",
            "初始大小": "1024"
        };

        function sync_ddl(i, t) {
            v[t] = i;
            let ts = ddl.join('\r');
            for (const key in v) {
                ts = ts.replace("{" + key + "}", v[key]);
            }
            let dta = document.getElementById("ddl_textarea");
            dta.value = ts;
        }

        function post_exec(b) {
            let ta = document.getElementById("ddl_textarea");
            if (ta.value.length == 0) {
                ta.focus();
                return;
            }
            if (window.confirm("确定创建表空间吗？")) {
                b.disabled = true;
                dbms.do_execute_ddl(ta.value, function() {
                    b.removeAttribute("disabled");
                });
            }
        }
    </script>
</head>

<body>
    <div style="margin: 5px; font-weight: bold;">创建参数</div>
    <div style="margin: 5px;">
        <table style="width:100%">
            <tr>
                <th style="width: 20%;">空间名称</th>
                <td style="width: 30%;"><input type="text" onblur="sync_ddl(this.value,'空间名称')" placeholder="表空间名称，必须符合命名规范(字母开头后跟字母数字下划线)" /></td>
                <td class="describe">必须，字符串开头，包含数字、下划线，长度最小3，最大30。</td>
            </tr>
            <tr>
                <th>空间类型</th>
                <td><input type="text" onblur="sync_ddl(this.value,'空间类型')" value="SMALLFILE" placeholder="BIGFILE | SMALLFILE" disabled/></td>
                <td class="describe">BIGFILE=1个大文件 | SMALLFILE=多个小文件</td>
            </tr>
            <tr>
                <th>数据文件</th>
                <td><input type="text" onblur="sync_ddl(this.value,'数据文件')" placeholder="数据文件路径" /></td>
                <td class="describe">创建表空间时会自动创建.DB后缀的文件，如果已存在则会报错</td>
            </tr>
            <tr>
                <th>初始大小</th>
                <td><input type="number" onblur="sync_ddl(this.value,'初始大小')" value="100" /></td>
                <td class="describe">初始数据文件大小，默认100M</td>
            </tr>
        </table>

    </div>
    <div style="margin: 5px; font-weight: bold;">预览命令</div>
    <div style="padding: 5px;">
        <textarea style="border: 1px solid #CCCCCC; margin: 0px; padding: 10px; resize: none; box-sizing: border-box; width: 100%;" id="ddl_textarea" rows="10" placeholder="输入参数后自动生成" autocomplete="off" maxlength="1024" required></textarea>
    </div>
    <div style="margin: 5px; text-align: center;">
        <button type="button" onclick="post_exec(this)">提交执行</button>
    </div>
    <div class="describe">
        <ol>
            <li>空间类型：permanent_tablespace_clause=永久 | temporary_tablespace_clause=临时 | undo_tablespace_clause=撤销</li>
            <li>MINIMUM EXTENT=最小段大小，BLOCKSIZE =块大小</li>
            <li>tablespace_encryption_clause 表空间加密=ENCRYPT | DECRYPT</li>
            <li>logging_clause：指定表空间中所有表、索引、物化视图、物化视图日志和分区的缺省日志记录属性。</li>
            <li>ilm_clause：使用ilm_clause为在表空间中创建的所有表指定缺省的“自动数据优化”设置</li>
            <li>storage_clause：使用storage_clause为在表空间中创建的所有对象指定存储参数</li>
            <li>ONLINE|OFFLINE 使用这些子句来确定表空间是联机还是脱机。此子句对临时表空间无效。</li>
            <li>extent_management_clause 如何管理表空间的扩展数据块</li>
        </ol>
    </div>
</body>

</html>