<#include "layout.ftl">
    <@head>
    </@head>
    <@body>
        <div class="describe">环境配置、运行时参数、数据库配置</div>
        <div>
            <table style="width: 100%;">
                <thead style="background-color:#eeeeee;">
                    <tr>
                        <th style="width: 200px;">ITEM</th>
                        <th>VALUE</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <th>arch</th>
                        <td>${os_arch}</td>
                    </tr>
                    <tr>
                        <th>os</th>
                        <td>${os_name}</td>
                    </tr>
                    <tr>
                        <th>PID</th>
                        <td>${rt_PID}<label style="color: #CCCCCC; margin-left: 5px;">TSKILL PID、KILL PID</label></td>
                    </tr>
                    <tr>
                        <th>user.dir</th>
                        <td>${rt_user_dir}<a style="color: #CCCCCC; margin-left: 5px;" target="_blank" href="/allProperty">查看更多</a></td>
                    </tr>
                    <tr>
                        <td colspan="2">数据库连接配置</td>
                    </tr>
                    <tr>
                        <th>url</th>
                        <td>${db_url}</td>
                    </tr>
                    <tr>
                        <th>driver</th>
                        <td>${db_driver}</td>
                    </tr>
                    <tr>
                        <th>username</th>
                        <td>${db_username}</td>
                    </tr>
                    <tr>
                        <th>password</th>
                        <td>${db_password}</td>
                    </tr>
                    <tr>
                        <th>backup</th>
                        <td>${db_backup}</td>
                    </tr>
                    <tr>
                        <th>table-page-row-size</th>
                        <td>${rt_paging_row_size}<label style="color: #CCCCCC; margin-left: 5px;">列表默认分页行数</label></td>
                    </tr>
                    <tr>
                        <th>default-export-version</th>
                        <td>${rt_default_export_version}<label style="color: #CCCCCC; margin-left: 5px;">默认导出版本</label></td>
                    </tr>
                </tbody>
                <tfoot>
                    <tr>
                        <th style="color:red;">${rt_auth_name}</th>
                        <td>
                            <button type="button" onclick="dbms.test(this)">测试连接</button>
                            <button type="button" onclick="dbms.refresh_config(this)">刷新配置</button>
                        </td>
                    </tr>
                </tfoot>
            </table>
        </div>
        <div style="color:#AAAAAA;font-style: italic;">
            <ol>
                <li>修改sys、system密码需要从sqlplus进入后使用password [sys|system]命令;</li>
                <li>修改一般用户密码：alter user ^system identified by abc123;</li>
                <li>创建或修改用户目录：create or replace directory dum_date_dir as '物理路径'(用单引号);</li>
                <li>目录授权给用户：grant read,write on [directory] dumpdir to [user];</li>
                <li>删除directory目录：drop directory [name];</li>
                <li>添加日志文件：ALTER DATABASE ADD LOGFILE GROUP 4 ('C:\Oracle\app\oradata\ORCL\REDO04.LOG') SIZE 200M;</li>
                <li>客户端允许连接的服务端版本，修改sqlnet.ora，SQLNET.ALLOWED_LOGON_VERSION_SERVER=8|9|10|11|12;</li>
                <li>服务端允许连接的客户端版本，修改sqlnet.ora，SQLNET.ALLOWED_LOGON_VERSION_CLIENT=8|9|10|11|12;</li>
                <li>模糊匹配特殊字符加转义符：LIKE '?\?%' ESCAPE '\'，查询限制返回行(v>12c):FETCH NEXT ? ROWS ONLY。</li>
            </ol>
        </div>
    </@body>