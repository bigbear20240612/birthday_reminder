@echo off
echo 开始测试礼物推荐多样性修复...
echo.

echo 1. 启动应用
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder

echo.
echo 2. 等待应用启动完成...
timeout /t 3 /nobreak > nul

echo.
echo 3. 清理日志并开始监控礼物推荐
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x

echo.
echo 4. 监控礼物推荐相关日志（3分钟）
echo 请在应用中尝试多次生成礼物推荐，观察内容是否有差异
echo 日志将显示礼物推荐的多样性信息...
echo.

"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog | findstr /C:"BirthdayReminder" | findstr /C:"礼物推荐"

echo.
echo 测试完成！