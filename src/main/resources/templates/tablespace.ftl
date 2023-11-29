<!DOCTYPE html>
<html>

<head>
    <meta charset="utf-8">
    <title>创建表空间</title>
    <link rel="stylesheet" href="/default.css">
    <script src="/dbms.js"></script>
    <script src="/dbms-plugin.js"></script>
    <script>
        var ddl = ["CREATE SMALLFILE",//是以多个文件的方式还是以大文件的方式创建
            "TABLESPACE {空间名称}",
            "DATAFILE '{数据文件}'",
            "SIZE {初始大小}M",
            "AUTOEXTEND ON NEXT 1024M",//自动扩展、每次
            //"MAXSIZE 20480M",//数据文件最大值
            "LOGGING",//写日志
            "EXTENT MANAGEMENT LOCAL",//区管理本地化
            "SEGMENT SPACE MANAGEMENT AUTO"];//自动管理段空间

        var v = { "空间名称": "空间名称", "数据文件": "数据文件", "初始大小": "1024" };
        function sync_ddl(i, t) {
            v[t] = i;
            let ts = ddl.join('\r');
            for (const key in v) {
                ts = ts.replace("{" + key + "}", v[key]);
            }
            let dta = document.getElementById("ddl_textarea");
            dta.value = ts;
        }
    </script>
</head>

<body>
    <div style="margin: 5px;">
        <table style="width:100%">
            <tr>
                <th>空间名称</th>
                <td><input type="text" onblur="sync_ddl(this.value,'空间名称')" placeholder="表空间名称，必须符合命名规范(字母开头后跟字母数字下划线)"></td>
            </tr>
            <tr>
                <th>数据文件</th>
                <td><input type="text" onblur="sync_ddl(this.value,'数据文件')" placeholder="数据文件物理路径，后缀.DBF"></td>
            </tr>
            <tr>
                <th>初始大小(M)</th>
                <td><input type="number" onblur="sync_ddl(this.value,'初始大小')" value="1024"></td>
            </tr>
        </table>

    </div>
    <div style="padding: 5px;">
        <textarea style="width:100%; height:200px; border: 1px solid #CCCCCC; margin: 0px; padding: 0px; "
            id="ddl_textarea"></textarea></div>
    <div style="margin: 5px;">
        <p>
            Use the CREATE TABLESPACE statement to create a tablespace, which is an allocation of space in the database
            that can contain schema objects.
        </p>
        <p>
            A permanent tablespace contains persistent schema objects. Objects in permanent tablespaces are stored in
            data files.
        </p>
        <p>
            An undo tablespace is a type of permanent tablespace used by Oracle Database to manage undo data if you are
            running your database in automatic undo management mode. Oracle strongly recommends that you use automatic
            undo management mode rather than using rollback segments for undo.
        </p>
        <p>
            A temporary tablespace contains schema objects only for the duration of a session. Objects in temporary
            tablespaces are stored in temp files.
        </p>
        <p>
            When you create a tablespace, it is initially a read/write tablespace. You can subsequently use the ALTER
            TABLESPACE statement to take the tablespace offline or online, add data files or temp files to it, or make
            it a read-only tablespace.
        </p>
        <p>
            You can also drop a tablespace from the database with the DROP TABLESPACE statement.
        </p>
    </div>
</body>

</html>