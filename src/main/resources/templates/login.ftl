<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <title>身份认证</title>
    <style>
        html,
        body {
            height: 100%;
            margin: 0px;
            padding: 0px;
            overflow: hidden;
            background-color: #023440;
        }
        
        .background {
            text-align: center;
        }
        
        .background span {
            margin-top: 10px;
            font-size: 15em;
            display: block;
            color: #f0edcc;
            -webkit-animation: shining 1s alternate infinite;
            animation: shining 1.5s alternate infinite;
        }
        
        @-webkit-keyframes shining {
            from {
                text-shadow: 0 0 8px lightblue, 0 0 15px lightblue, 0 0 20px lightblue, 0 0 30px skyblue, 0 0 40px skyblue, 0 0 50px skyblue;
            }
            to {
                text-shadow: 0 0 5px lightblue, 0 0 10px lightblue, 0 0 15px lightblue, 0 0 20px skyblue, 0 0 25px skyblue, 0 0 30px skyblue;
            }
        }
        
        #login-dialog {
            display: flex;
            border: 1px solid #cccccc;
            padding: 0px;
            background-color: #222;
            border-radius: 5px;
        }
    </style>
    <script>
        window.onload = function() {
            let da = document.getElementById('login-dialog');
            da.showModal();
        }
    </script>
</head>

<body>
    <div class="background">
        <span>DBMS</span>
    </div>
    <div style="color: #f0edcc; position:fixed; bottom: 10px; width: 100%; text-align: center;">com.bigcat.dbms</div>
    <dialog id="login-dialog" class="gradient-border">
        <form action="/login" method="post">
            <div style="background-color: #4f586b; padding: 10px; font-weight: bold; font-size:1.2em;color:#dde2f1">
                身份认证
            </div>
            <div>&nbsp;</div>
            <div style="margin: 0px;padding: 20px;">
                <input type="text" required="true" placeholder="尊姓大名" name="authName" style="width: 300px; height: 30px; font-size: 1.5em;" pattern="^\w{3,30}$" maxlength="30" minlength="3" required>
            </div>
            <div style="margin: 0px;padding: 20px;">
                <input type="password" required="true" placeholder="认证密钥" name="authCode" style="width: 300px; height: 30px; font-size: 1.5em;" pattern="^\w{3,30}$" maxlength="30" minlength="3" required>
            </div>
            <div style="margin: 0px;padding: 0px 20px; color: #Cfd468;">${error}</div>
            <div style="text-align: center; padding-bottom: 1em;">
                <button type="submit" style="width:120px; height: 30px; cursor: pointer;color:#121212;font-weight: bold;">认 证</button>
            </div>
        </form>
    </dialog>
</body>

</html>