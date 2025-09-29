@echo off
echo ========================================
echo 验证生日提醒应用联系人数据
echo ========================================
echo.

echo 1. 重新安装应用...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" install -r "D:\data\huawei\birthday_reminder\entry\build\default\outputs\default\entry-default-unsigned.hap"

echo.
echo 2. 启动应用...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder

echo.
echo 3. 等待应用初始化...
timeout /t 3 >nul

echo.
echo 4. 检查联系人数据加载情况...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog -x && hilog -t BirthdayReminder -t 5" | findstr /C:"ContactService" /C:"contacts" /C:"birthday"

echo.
echo ========================================
echo 验证完成！
echo ========================================
pause