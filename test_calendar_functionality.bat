@echo off
echo ====== 测试日历页面功能 ======
echo.

echo 1. 启动应用...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder
timeout /t 3 /nobreak

echo.
echo 2. 检查今日生日检测（后台逻辑）...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog | grep -E 'Found today birthday.*七月盛夏|getTodayBirthdayContacts.*returning.*1' | tail -5"
echo.

echo 3. 清除日志并监控CalendarPage活动...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x
timeout /t 2 /nobreak

echo.
echo 请手动操作：
echo - 点击底部导航栏的"日历"图标
echo - 点击9月19日的日期
echo - 查看是否显示"七月盛夏"联系人
echo.
echo 4. 监控CalendarPage日志（30秒）...
timeout /t 5 /nobreak
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "timeout 25 hilog | grep -E 'CalendarPage|Selected date.*2025-09-19|七月盛夏|generateCalendarDays'"

echo.
echo ====== 测试完成 ======
pause