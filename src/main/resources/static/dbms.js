var dbms = {
    baseUrl: "/dbms/",
    init: function() {
        var menuLi = document.getElementById("menuLi");
        var menuData = this.getMenu();
        //添加帮助
        menuData.push({ label: "帮助", url: "https://hvcvhgc1n0.feishu.cn/docs/doccnpgLAhwqAgZxvzNirlHehOf", popup: true });
        //添加注销
        menuData.push({ label: "注销", url: "/login?logout=1", confirm: "确认退出？" });
        //todo:超过10个，要使用[更多]
        for (let index = 0; index < menuData.length; index++) {
            const element = menuData[index];
            const item = document.createElement("td");
            item.onclick = function(element) {
                return function() {
                    if (element.confirm) {
                        if (!window.confirm(element.confirm)) {
                            return false;
                        }
                    }
                    if (element.popup) {
                        window.open(element.url)
                    } else {
                        dbms.jump(element.url)
                    }
                }
            }(element);
            item.innerText = element.label;
            menuLi.append(item);
        }
        var me = this;
        window.onload = function() {
            //弹出窗口
            me.maskingEl = document.getElementById("masking");
            me.popupEl = document.getElementById("popup");
            me.popup_title = document.getElementById("popup-title");
            me.popup_body = document.getElementById("popup-body");

            var popup_close = document.getElementById("popup-close");
            popup_close.onclick = me.maskingEl.onclick = function() {
                me.popup_body.removeAttribute("src");
                me.maskingEl.style.display = "none";
                me.popupEl.style.display = "none";
            };

            me.popup_title.onmousedown = function(event) {
                //按下(左键，右键忽略)
                console.log(event);
                me.popup_div.mousedown = true;
                me.popup_title.style.cursor = "move";
                me.popup_div.x = event.clientX - dbms.popupEl.offsetLeft;
                me.popup_div.y = event.clientY - dbms.popupEl.offsetTop;
            };
            document.onmousemove = function(event) {
                //移动
                if (me.popup_div.mousedown) {
                    me.popup_body.style.visibility = "hidden";
                    me.popupEl.style.left = (event.clientX - me.popup_div.x) + "px";
                    me.popupEl.style.top = (event.clientY - me.popup_div.y) + "px";
                }
            };
            me.popup_title.onmouseup = function(event) {
                //释放
                me.popup_div.mousedown = false;
                me.popup_title.style.removeProperty("cursor");
                me.popup_body.style.removeProperty("visibility");
            };
        };
    },
    ajax: function(args) {
        args.method = (args.method || "GET").toUpperCase();
        if (args.async == undefined) args.async = true;
        /**
         * 正常：loadstart->progress->load->loadend
         * 异常：loadstart->[progress->]error->loadend
         * 终止：loadstart->[progress->]abort->loadend
         * onabort,onerror,onload,onloadend,onloadstart,onprogress,ontimeout
         */
        var xhr = new XMLHttpRequest();
        if (args.start)
            xhr.onloadstart = function() { args.start(this) }; //开始
        if (args.progress)
            xhr.onprogress = function() { args.progress(this) }; //传输(0/*)
        if (args.success || args.error)
            xhr.onload = function() { if (this.status == 200) { args.success(this) } else { args.error(this) } }; //成功(1/2)，有点奇怪
        if (args.error) //好像不会执行
            xhr.onerror = function() { args.error(this) }; //失败(1/2)
        if (args.complete)
            xhr.onloadend = function() { args.complete(this) }; //完成
        /**
         * DONE=4,HEADERS_RECEIVED=2,LOADING=3,OPENED=1,UNSENT=0
         */
        xhr.onreadystatechange = function() {
            console.log(args.url + ",readyState:" + xhr.readyState + ",status:" + xhr.status);
        };
        //同步时不能设置超时
        args.async && (xhr.timeout = args.timeout || 5000); //5秒超时
        if (args.method == "GET") {
            if (args.data) {
                throw new Error('get 参数还没有设置!');
            } else {
                xhr.open(args.method, args.url, args.async);
            }
            xhr.send();
        } else {
            xhr.open(args.method, args.url, args.async);
            if (args.data) {
                //表单传递&BODY传递
                xhr.setRequestHeader("Content-Type", "application/x-www-form-urlencoded");
                let dataStr = [];
                for (const key in args.data) {
                    if (args.data.hasOwnProperty(key)) {
                        const element = args.data[key];
                        dataStr.push(key + "=" + encodeURIComponent(element));
                    }
                }
                xhr.send(dataStr.join("&"));
            } else {
                xhr.send();
            }
        }
    },
    jump: function(url) {
        //跳转页面
        location.href = url;
    },
    maskingEl: null,
    popupEl: null,
    popup_title: null,
    popup_body: null,
    popup_div: {
        mousedown: false,
        x: 100,
        y: 100
    },
    popup: function(title, url) {
        this.maskingEl.style.removeProperty("display");
        this.popupEl.style.removeProperty("display");

        var wh = window.innerHeight;
        var ww = window.innerWidth;

        this.maskingEl.style.width = ww + "px";
        this.maskingEl.style.height = wh + "px";

        let offsetX = 120; //边距-上下
        let offsetY = 240; //边距-左右

        this.popupEl.style.top = offsetX + "px";
        this.popupEl.style.left = offsetY + "px";

        this.popup_title.innerText = title;
        this.popup_body.src = url;
        //减2个左右，3个上下
        this.popup_body.style.width = (ww - offsetY - offsetY) + "px";
        this.popup_body.style.height = (wh - offsetX - offsetX - this.popup_title.offsetHeight) + "px";
    },
    //a=按钮，fn=函数，sp=静态参数，arguments[3...]=动参（动参要替换静参中的占位符）
    callback: function(a, fn, sp) {
        var argLen = arguments.length;
        if (fn && argLen > 1) {
            var dp = {};
            var s = [a, sp, dp];
            if (argLen > 3) {
                var tr = a.parentElement.parentElement;
                if (tr && tr.tagName == 'TR') {
                    for (var i = 3; i < arguments.length; i++) {
                        var k = arguments[i];
                        var td = tr.getElementsByClassName(k);
                        if (td.length) {
                            dp[k] = td[0].innerText;
                        } else {
                            dp[k] = null;
                        }
                    }
                } else {
                    var qs = location.search;
                    if (qs && qs.length > 1) {
                        var qs_kv = new URLSearchParams (qs);
                        //从queryString获取
                        for (var i = 3; i < arguments.length; i++) {
                            var k = arguments[i];
                            if (qs_kv.has(k)) {
                                dp[k] = qs_kv.get(k);
                            } else {
                                dp[k] = null;
                            }
                        }
                    }
                }
            }
            fn.apply(this, s);
        } else {
            console.log("操作" + a.innerText + "未配置函数。");
        }
    },
    pageIndex: 1,
    more: function(a, type) {
        a.innerText = "请稍后……";
        let me = this;
        //ajax 请求 下一页
        me.ajax({
            url: "/dbms/paging/" + type + "/" + (me.pageIndex + 1) + location.search, //要将页面参数传递回去获取过滤值
            success: function(xhr) {
                let result = JSON.parse(xhr.responseText);
                if (result) {
                    let rows = result.data;
                    if (rows && rows.length > 0) {
                        console.log("将渲染数据行:" + rows.length);
                        let table_body = document.getElementById('table_body');
                        let table_body_last_tr = table_body.lastElementChild;
                        let last_index = parseInt(table_body_last_tr.firstElementChild.innerText) + 1;
                        let fields = result.fields;
                        for (let index = 0; index < rows.length; index++) {
                            const row = rows[index];
                            let copy_tr = table_body_last_tr.cloneNode(true);
                            copy_tr.firstElementChild.innerText = last_index++;
                            for (let j = 0; j < fields.length; j++) {
                                copy_tr.children[j + 1].innerText = row[fields[j]] || "";
                            }
                            table_body.append(copy_tr);
                        }
                    }
                    //还有更多数据
                    if (result.more) {
                        me.pageIndex++;
                    } else {
                        a.parentElement.remove();
                    }
                } else {
                    console.log("请求返回数据异常");
                }
            },
            complete: function() {
                a.innerText = "加载更多";
            }
        });
    },
    //执行DDL
    do_execute_ddl: function(ddl, complete) {
        this.ajax({
            url: "/dbms/exec/ddl",
            method: "POST",
            data: { cmd: ddl },
            success: function(xhr) {
                //TODO 功能保证提交DDL之后都会刷新顶层页面
                top.location.reload();
            },
            error: function(xhr) {
                let rt = xhr.responseText;
                //执行异常(返回的数据默认是Json格式)
                if (rt) {
                    let error = JSON.parse(rt);
                    alert(error.message);
                }
            },
            complete: complete
        });
    },
    //执行DDL(2次确认)
    execute_ddl: function(a, ddl, args) {
        for (const key in args) {
            ddl = ddl.replaceAll("\{" + key + "\}", args[key]);
        }
        ddl = window.prompt('确定已知晓执行以下脚本造成的后果?', ddl);
        if (ddl != null) {
            if (window.confirm("确定要执行下面的脚本吗？\n" + ddl)) {
                this.do_execute_ddl(ddl);
            }
        }
    },
    //显示命令，在CMD窗口
    show_command: function(a, cmd, args) {
        for (const key in args) {
            cmd = cmd.replaceAll("\{" + key + "\}", args[key]);
        }
        window.prompt("复制到命令行执行:", cmd);
    },
    //弹出url（边距120/240）
    popup_url: function(a, url, args) {
        let title = a.innerText + table_title;
        for (const key in args) {
            let value = args[key] || "";
            url = url.replaceAll("\{" + key + "\}", value);
            title += " / " + value;
        }
        this.popup(title, url);
    },
    //跳转url（带页头菜单）
    jump_url: function(a, url, args) {
        for (const key in args) {
            let value = args[key] || "";
            url = url.replaceAll("\{" + key + "\}", value);
        }
        this.jump(url);
    },
    //新窗口打开url
    open_url: function(a, url, args) {
        for (const key in args) {
            let value = args[key] || "";
            url = url.replaceAll("\{" + key + "\}", value);
        }
        window.open(url);
    },
};
//获取菜单
dbms.getMenu = function() {
    return [{
        label: "表空间",
        url: "/dbms/tablespaces"
    }, {
        label: "数据文件",
        url: "/dbms/data-files"
    }, {
        label: "用户",
        url: "/dbms/users"
    }, {
        label: "会话",
        url: "/dbms/session"
    }];
};
//测试连接
dbms.test = function(btn) {
    btn.disabled = true;
    this.ajax({
        url: "/dbms/test",
        success: function(xhr) {
            alert(xhr.responseText);
        },
        error: function(xhr) {
            alert("连接失败");
        },
        complete: function() {
            btn.removeAttribute("disabled");
        }
    });
};
//刷新配置
dbms.refresh_config = function(op) {
    op.disabled = true;
    this.ajax({
        url: "/dbms/refresh-config",
        success: function(xhr) {
            location.reload();
        },
        complete: function() {
            op.removeAttribute("disabled");
        }
    });
};