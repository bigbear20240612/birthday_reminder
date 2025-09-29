@echo off
echo 开始测试AI参数差异...
echo.

echo 1. 启动应用
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder

echo.
echo 2. 等待应用启动完成...
timeout /t 3 /nobreak > nul

echo.
echo 3. 清理日志并开始监控AI调用
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x

echo.
echo 4. 监控AI参数调用日志（5分钟）
echo 请在应用中尝试不同的风格、场合和输出模式组合
echo 日志将显示具体的参数传递情况...
echo.

"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog | findstr /C:"SimpleAIService" /C:"CallRealAPI" /C:"Style:" /C:"Occasion:" /C:"Model:"

echo.
echo 测试完成！