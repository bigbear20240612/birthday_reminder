@echo off
echo ========================================
echo 测试真实AI礼物推荐功能
echo ========================================
echo.

echo 1. 清理日志
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x

echo.
echo 2. 开始监控AI礼物推荐
echo 请在应用中：
echo   a) 进入祝福语页面
echo   b) 选择一个联系人
echo   c) 点击"礼物推荐"功能
echo   d) 输入不同的需求（如：实用、纪念品、时尚等）
echo   e) 多次生成，观察内容是否每次都不同
echo.

echo 监控真实AI调用日志...
echo.

"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog | findstr /C:"BirthdayReminder" | findstr /C:"Calling real AI model\|Real AI gift\|Gift recommendation\|generateGreeting.*CUSTOM\|CallRealAPI"