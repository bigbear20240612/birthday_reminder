@echo off
echo 测试生日提醒应用功能
echo =====================

echo 1. 检查应用状态...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell ps | findstr "birthday_reminder"

echo.
echo 2. 查看应用启动日志...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog | grep 'BirthdayReminder.*total contacts' | tail -5"

echo.
echo 3. 查看农历转换日志...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog | grep 'Debug.*Calculating lunar birthday' | tail -3"

echo.
echo 4. 查看今日生日统计...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog | grep 'Today.*Week.*Month' | tail -3"

echo.
echo 测试完成！
pause