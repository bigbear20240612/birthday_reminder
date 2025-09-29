@echo off
echo =============================================
echo 生日提醒应用 - 完整功能测试
echo =============================================

echo.
echo 1. 启动应用...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder

echo.
echo 2. 等待应用启动（5秒）...
timeout /t 5 /nobreak > nul

echo.
echo 3. 清除日志并监控应用日志...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog -x"

echo.
echo 4. 监控应用功能日志（30秒）...
echo    - 首页统计数据加载
echo    - 日历点击功能
echo    - 纪念日和代办事项添加
echo    - 联系人数据管理
echo.
echo 请在应用中进行以下测试操作：
echo [1] 查看首页统计数据是否正确显示纪念日和代办事项
echo [2] 切换到日历页面，点击任意日期查看是否显示信息面板
echo [3] 在日历中添加纪念日，选择真实联系人
echo [4] 在日历中添加代办事项
echo [5] 返回首页查看统计数据是否更新
echo [6] 查看日历中是否显示相应的标识符（💝📝🎂等）
echo.

"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog -t BirthdayReminder -t 30"

echo.
echo =============================================
echo 功能测试完成！
echo =============================================