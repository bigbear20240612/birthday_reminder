@echo off
chcp 65001 >nul
echo ========================================
echo AI提示词构建完整性验证测试
echo ========================================
echo.

echo 1. 启动应用并清理日志
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x
echo.

echo 2. 请在应用中进行以下精确测试步骤：
echo.
echo   【测试案例1 - 战友情深主题，100字】：
echo   a) 打开应用，点击"祝福语💝"标签
echo   b) 选择联系人：秋月明辉
echo   c) 在"相关描述"框输入：
echo      "战友情深，多年来一起并肩作战，感谢他的支持和陪伴，希望他身体健康"
echo   d) 在"指定字数"框输入：100
echo   e) 点击"生成祝福语"按钮
echo.

echo 3. 开始监控提示词构建相关日志（45秒）...
timeout /t 5 /nobreak >nul
echo 监控开始...

"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "timeout 45 hilog | grep -E 'BirthdayReminder.*buildGreetingPrompt|BirthdayReminder.*Adding user description|BirthdayReminder.*Word count requirement|BirthdayReminder.*Complete constructed prompt'"
