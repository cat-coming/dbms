<!DOCTYPE html>
<html>
<#macro head>

    <head>
        <meta charset="utf-8">
        <title>DBMS - com.bigcat</title>
        <link rel="stylesheet" href="/default.css">
        <script src="/dbms.js"></script>
        <script src="/dbms-plugin.js"></script>
        <#nested>
    </head>
</#macro>
<!--head/body-->
<#macro body>

    <body>
        <div class="top">
            <table class="menu">
                <tr id="menuLi">
                    <td onclick="dbms.jump('/config')">连接配置</td>
                </tr>
            </table>
        </div>
        <script>
            dbms.init();

        </script>
        <div style="padding: 5px;">
            <#nested>
        </div>
        <div id="masking" style="display: none;"></div>
        <div id="popup" style="display: none;">
            <div id="popup-title"></div>
            <a id="popup-close">关闭</a>
            <div style="border:1px solid #787878;">
                <iframe id="popup-body">浏览器不支持iframe标签</iframe>
            </div>
        </div>
    </body>

</html>
</#macro>