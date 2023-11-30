//重写获取菜单的
var overGetMenu = dbms.getMenu;
dbms.getMenu = function() {
    var a = overGetMenu();
    a.push({
        label: "对象锁",
        url: "/dbms/locked-object"
    });
    a.push({
        label: "转储任务",
        url: "/dbms/datapump-jobs"
    });
    //    a.push({
    //        label: "远程DB连接", url: "/dbms/db-links"
    //    });
    a.push({
        label: "转储文件",
        url: "/dpdump/directory"
    });
    return a;
};
//查看任务(命令行执行，需要在服务器上执行)
dbms.view_datapump_job = function(a, args, dp) {
    let kv = { "EXPORT": "EXPDP", "IMPORT": "IMPDP" };
    let v = kv[dp.OPERATION] || "未知";
    window.prompt("请将以下命令复制到SQLPLUS中执行", v + " system/****** ATTACH=" + dp["JOB_NAME"]);
};