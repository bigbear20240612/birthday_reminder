@echo off
REM 测试祝福语页面联系人选择功能脚本
echo ======================================
echo 测试祝福语页面联系人选择功能
echo ======================================

echo 1. 安装最新版本应用...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" install -r "D:\data\huawei\birthday_reminder\entry\build\default\outputs\default\entry-default-unsigned.hap"

echo.
echo 2. 启动应用...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder

echo.
echo 3. 等待应用启动完成...
timeout /t 3 /nobreak

echo.
echo 4. 监控应用日志...
echo 请按以下步骤测试:
echo - 1. 点击底部"祝福语"标签进入祝福语页面
echo - 2. 在智能生成部分点击"选择联系人"按钮
echo - 3. 查看弹出的联系人选择对话框是否显示真实保存的联系人
echo - 4. 选择一个联系人后，点击"更换"按钮
echo - 5. 再次查看联系人选择对话框功能是否正常
echo.
echo 预期结果:
echo - 联系人选择对话框显示所有真实保存的联系人（包括年龄信息）
echo - 点击联系人后自动关闭对话框并选择该联系人
echo - 选择的联系人信息显示在卡片中，包括姓名、关系、年龄
echo - "更换"按钮功能正常，可以重新选择联系人

echo.
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog -x && hilog | grep -E 'BirthdayReminder.*Selected contact for greeting|BirthdayReminder.*showContactSelectionForGreeting|BirthdayReminder.*Contact selector'"

pause