<!DOCTYPE html>
<html>
<#macro head>

    <head>
        <meta charset="utf-8">
        <title>DBMS - com.bigcat</title>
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

            .top {
                position: sticky;
                top: 0px;
                left: 0px;
                margin: 0px;
                padding: 0px;
                background-color: #EEEEEE;
            }

            .menu {
                list-style: none;
                margin: 0px;
                padding: 0px 5px;
                user-select: none;
            }

            .menu li {
                display: inline-block;
                background-color: #BBBBBB;
                color: #0069c2;
                margin: 0px 2px;
                padding: 5px;
                width: 150px;
                text-align: center;
            }

            .menu li:hover {
                color: #FFFFFF;
                background-color: #999999;
                cursor: pointer;
            }

            #masking {
                position: fixed;
                left: 0px;
                top: 0px;
                width: 100%;
                height: 1000px;
                overflow: hidden;
                background-color: darkgray;
                opacity: 0.2;
                z-index: 9;
            }

            #popup {
                position: fixed;
                z-index: 10;
            }

            #popup-title {
                background-color: #AAAAAA;
                border-radius: 5px 5px 0px 0px;
                border: 1px solid #787878;
                border-bottom: none;
                padding-left: 10px;
                user-select: none;
                line-height: 45px;
            }

            #popup-close {
                position: absolute;
                right: 15px;
                top: 15px;
                cursor: pointer;
                color: #0069C2;
                user-select: none;
            }

            iframe#popup-body {
                background-color: #FFFFFF;
                border: none;
                display: block;
            }
        </style>
        <script src="/dbms.js"></script>
        <script src="/dbms-plugin.js"></script>
        <#nested>
    </head>
</#macro>
<!--head/body-->
<#macro body>

    <body>
        <div class="top">
            <ul id="menuLi" class="menu">
                <li onclick="dbms.jump('/config')">连接配置</li>
            </ul>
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
            <div style="border:1px solid #787878;"><iframe id="popup-body">浏览器不支持iframe标签</iframe></div>
        </div>
    </body>

</html>
</#macro>