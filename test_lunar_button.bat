@echo off
echo 正在测试"今日农历"按钮功能...

REM 启动应用
echo 1. 启动生日提醒应用...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder

REM 等待应用启动
echo 2. 等待应用启动...
timeout /t 3 /nobreak > nul

REM 监控添加联系人前的日志
echo 3. 检查初始数据状态...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog -x && hilog | grep -A1 -B1 'Updated birthday stats'"

echo.
echo ===========================================
echo 测试完成!
echo 请在应用界面点击"今日农历"按钮测试功能
echo 观察数据概览中的数字是否正确更新
echo ===========================================
echo.