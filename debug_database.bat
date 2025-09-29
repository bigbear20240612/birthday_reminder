@echo off
echo === 生日提醒应用调试工具 ===
cd /d "D:\data\huawei\birthday_reminder"

echo 1. 安装应用到设备...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" install -r "D:\data\huawei\birthday_reminder\entry\build\default\outputs\default\entry-default-unsigned.hap"

echo 2. 启动应用...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell am start -n com.bear.birthday_reminder/EntryAbility

echo 3. 查看日志 (包含农历计算调试信息)...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -t BirthdayReminder

pause