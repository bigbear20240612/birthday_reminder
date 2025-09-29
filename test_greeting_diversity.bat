@echo off
echo ========================================
echo 测试祝福语生成多样性
echo ========================================
echo.

echo 1. 清理日志
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x

echo.
echo 2. 等待应用启动...
timeout /t 2 /nobreak > nul

echo.
echo 3. 开始监控祝福语生成
echo 请在应用中多次生成祝福语，观察生成标识和内容
echo.

"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog | findstr /C:"BirthdayReminder" | findstr /C:"生成标识\|CallRealAPI\|SimpleAIService\|generateGreeting"