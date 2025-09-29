@echo off
echo ====== 测试日历点击功能 ======
echo.

echo 1. 强制停止并重新启动应用...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell am force-stop com.bear.birthday_reminder
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder

echo.
echo 2. 清除日志并等待应用启动完成...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x
timeout /t 5 /nobreak

echo.
echo 3. 检查应用启动后的生日检测...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog | grep -E 'Found today birthday.*七月盛夏|getTodayBirthdayContacts.*returning.*1' | head -3"

echo.
echo ====== 请手动测试日历点击功能 ======
echo 请按照以下步骤操作：
echo 1. 在设备上点击底部导航栏的"日历"图标（📅）
echo 2. 等待日历页面加载完成
echo 3. 点击9月19日的日期
echo 4. 检查是否显示"七月盛夏"联系人信息
echo 5. 检查是否还有灰屏问题
echo.

echo 4. 监控日历页面相关日志（30秒）...
echo 如果看到 "Selected date" 或 "CalendarPage" 的日志，说明点击功能正常工作
echo.
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "timeout 30 hilog | grep -E 'Selected date|CalendarPage|generateCalendarDays|onDateSelect|七月盛夏'"

echo.
echo ====== 测试完成 ======
pause