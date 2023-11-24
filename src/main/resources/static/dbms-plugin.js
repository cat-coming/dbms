//重写获取菜单的
var overGetMenu = dbms.getMenu;
dbms.getMenu = function () {
    var a = overGetMenu();
    a.push({
        label: "对象锁", url: "/dbms/locked-object"
    });
    a.push({
        label: "数据泵任务", url: "/dbms/datapump-jobs"
    });
    //    a.push({
    //        label: "远程DB连接", url: "/dbms/db-links"
    //    });
    a.push({
        label: "数据泵目录", url: "/dpdump/directory"
    });
    return a;
};

//表空间段
dbms.popup_tablespace_segments = function (a, tablespace) {
    dbms.popup("表空间"+tablespace+"段", "/dbms/tablespace-segments?display=table&TABLESPACE=" + tablespace);
};
//用户段
dbms.popup_user_segments = function (a, user) {
    dbms.popup("用户"+user+"段", "/dbms/user-segments?display=table&OWNER=" + user);
};
//用户导出
dbms.user_expdp = function (a, tablespace, user) {
    dbms.popup("导出用户" + tablespace + "/" + user, "/expdp/" + tablespace + "/" + user);
};
//用户表
dbms.popup_user_tables = function (a, user) {
    dbms.jump("/dbms/tables?OWNER=" + user);
};
//用户视图
dbms.popup_user_views = function (a, user) {
    dbms.popup("用户"+user+"视图", "/dbms/views?display=table&OWNER=" + user);
};
//用户索引
dbms.popup_user_indexs = function (a, user) {
    dbms.popup("用户"+user+"索引", "/dbms/indexs?display=table&OWNER=" + user);
};
//用户回收站
dbms.popup_user_recyclebin = function (a, user) {
    dbms.popup("用户"+user+"回收站", "/dbms/user-recyclebin?display=table&OWNER=" + user);
};