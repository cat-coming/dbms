<#include "layout.ftl">
    <@head>
        <script>
            //选择文件
            function select_dump_file(a) {
                let ulf = document.getElementById("up-load-file");
                ulf.click();
            }
            //执行上传
            function upload_dump_file(i) {
                i.parentElement.submit();
            }
            //导入预览
            function impdp_preview(a) {
                //a-td-tr
                let tr = a.parentElement.parentElement;
                let file_name = tr.children[1].innerText;
                document.getElementById('impdp-dumpfile').value = file_name;
                document.getElementById('impdp-dialog').showModal();

                let ns = file_name.split('-');
                document.getElementById('impdp-old-ts').value = ns[0];
                document.getElementById('impdp-old-sc').value = ns[1];
                document.getElementById('impdp-new-ts').value = ns[0];
                document.getElementById('impdp-new-sc').value = ns[1];

                document.getElementById('impdp-query').value = '';
            }
            //开始导入
            function exec_impdp(b) {
                if (confirm("禁止同时导入，会导致统计表死锁。确认继续？")) {
                    b.disabled = true;
                    dbms.ajax({
                        url: "/dpdump/impdp?dumpfile=" + encodeURI(document.getElementById('impdp-dumpfile').value),
                        method: "POST",
                        data: {
                            acc: document.getElementById('impdp-sys-acc').value,
                            pwd: document.getElementById('impdp-sys-pwd').value,
                            instance: document.getElementById('impdp-instance').value,
                            directory: document.getElementById('impdp-directory').value,
                            old_ts: document.getElementById('impdp-old-ts').value,
                            old_sc: document.getElementById('impdp-old-sc').value,
                            new_ts: document.getElementById('impdp-new-ts').value,
                            new_sc: document.getElementById('impdp-new-sc').value,
                            query: document.getElementById('impdp-query').value
                        },
                        success: function() {
                            //任务已提交，可以到数据泵界面查看任务执行情况
                            if (confirm("导入任务已提交，确定可到任务界面查看执行情况")) {
                                var d = top.dbms || dbms;
                                d.jump("/dbms/datapump-jobs");
                            } else {
                                document.getElementById('impdp-dialog').close();
                            }
                        },
                        complete: function() {
                            b.removeAttribute("disabled");
                        }
                    });
                }
            }
        </script>
    </@head>

    <@body>
        <div class="describe">目录${directory}下的所有DMP文件，可通过DBA_DIRECTORIES查询。禁止同时导入，会导致DBMS_STATS_ID_MAP_TAB表死锁。
            <div class="function"><a href="#上传" onclick="select_dump_file()">上传</a>
                <form method="post" enctype="multipart/form-data" action="/dpdump/upload" style="display: none;">
                    <input id="up-load-file" name="dumpfile" type="file" accept=".dmp" onchange="upload_dump_file(this)" />
                </form>
            </div>
        </div>
        <table style="width: 100%;" class="list">
            <thead id="table_head">
                <th>#</th>
                <th>文件名</th>
                <th>修改时间</th>
                <th>文件大小(M)</th>
                <th style="width:120px; text-align:center;">操作</th>
            </thead>
            <tbody id="table_body">
                <#list fileList as file>
                    <tr>
                        <td class="ln">${file?index+1}</td>
                        <td>${file.NAME}</td>
                        <td>${file.UPDATE_TIME}</td>
                        <td>${file.FILE_SIZE}</td>
                        <td style="text-align: center;">
                            <a href="#导入" onclick="impdp_preview(this)">导入</a>
                            <a href="/dpdump/download/${file.NAME}" onclick="return confirm('确定要下载吗？')">下载</a>
                            <a href="/dpdump/delete/${file.NAME}" onclick="return confirm('确定要删除吗？')">删除</a>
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
        <div style="text-align:center; margin: 5px;">
            <label>共 ${rows_total} 行</label>
        </div>
        <dialog id="impdp-dialog" style="padding: 0px; border: 1px solid #BBBBBB; border-radius: 3px;">
            <div style="padding: 10px; background-color: #CCCCCC;">导入配置</div>
            <div style="margin: 3px;">
                <table style="width: 100%;">
                    <tr>
                        <th style="width: 15%;">系统账户</th>
                        <td style="width: 35%;"><input type="text" id="impdp-sys-acc" value="${username}" /></td>
                        <th style="width: 15%;">系统密码</th>
                        <td style="width: 35%;"><input type="text" id="impdp-sys-pwd" value="${password}" /></td>
                    </tr>
                    <tr>
                        <th>服务实例</th>
                        <td><input type="text" id="impdp-instance" value="orcl" /></td>
                        <th>转储目录</th>
                        <td><input type="text" id="impdp-directory" value="data_pump_dir" /></td>
                    </tr>
                    <tr>
                        <th>数据文件</th>
                        <td colspan="3"><input type="text" id="impdp-dumpfile" /></td>
                    </tr>
                    <tr>
                        <th>原表空间</th>
                        <td><input type="text" id="impdp-old-ts" /></td>
                        <th>原架构名</th>
                        <td><input type="text" id="impdp-old-sc" /></td>
                    </tr>
                    <tr>
                        <th>新表空间</th>
                        <td><input type="text" id="impdp-new-ts" /></td>
                        <th>新架构名</th>
                        <td><input type="text" id="impdp-new-sc" /></td>
                    </tr>
                    <tr>
                        <th>数据过滤</th>
                        <td colspan="3"><input type="text" id="impdp-query" placeholder='过滤数据表名称(字母数字下划线)，多个使用英文逗号分隔' title="如果表包含大文本或二进制，还是会有问题，建议导出时就做好过滤" /></td>
                    </tr>
                </table>
            </div>
            <div style="text-align: right; padding: 5px;">
                <button type="button" onclick="exec_impdp(this)">确定</button>
                <button type="button" onclick="document.getElementById('impdp-dialog').close()">取消</button>
            </div>
        </dialog>
    </@body>