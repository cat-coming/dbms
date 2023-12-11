@echo off
cd /d %~dp0
:修改控制台活动代码页=utf-8,默认如果是936则是GBK
chcp 65001
:使用控制台运行java
D:\Java\jdk1.8.0_251\bin\java -jar -XX:MetaspaceSize=128m -XX:MaxMetaspaceSize=512m -Xms512m -Xmx10240m -XX:SurvivorRatio=8 -XX:+UseConcMarkSweepGC -Dfile.encoding=UTF-8 ./target/dbms-1.0-SNAPSHOT-exec.jar
