@echo off
echo ==================================================
echo 测试纪念日和代办事项功能
echo ==================================================
echo.

echo 1. 强制关闭应用
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell am force-stop com.bear.birthday_reminder

echo.
echo 2. 清除hilog
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x

echo.
echo 3. 启动应用
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder

echo.
echo 4. 等待应用启动...
timeout /t 3 > nul

echo.
echo ==================================================
echo 测试说明：
echo 1. 首页应该显示纪念日和代办事项的统计数字 (目前应该是0)
echo 2. 切换到日历页面 (点击下方日历tab)
echo 3. 点击任意日期 (例如今天或明天的日期)
echo 4. 应该弹出日期操作面板，包含：
echo    - 日期信息显示
echo    - 🎉 添加纪念日 按钮 (红色)
echo    - 📝 添加代办 按钮 (绿色)
echo 5. 点击添加纪念日应该弹出纪念日添加对话框
echo 6. 点击添加代办应该弹出代办事项添加对话框
echo ==================================================
echo.

echo 5. 监控日志输出 (Ctrl+C 停止监控):
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog | grep -E 'BirthdayReminder.*handleDateClick|BirthdayReminder.*Anniversary|BirthdayReminder.*Todo|BirthdayReminder.*Panel'"