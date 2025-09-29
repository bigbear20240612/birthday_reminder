@echo off
chcp 65001 >nul
echo ========================================
echo 增强型祝福语生成功能深度调试测试
echo ========================================
echo.

echo 1. 检查应用运行状态
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell ps | findstr birthday_reminder
echo.

echo 2. 清理日志缓存
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x
echo.

echo 3. 强制重启应用确保最新代码生效
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell am force-stop com.bear.birthday_reminder
timeout /t 2 /nobreak >nul
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder
echo.

echo 4. 监控增强功能相关的详细日志
echo 请在应用中进行以下精确操作：
echo.
echo   【具体测试步骤】：
echo   a) 打开应用，点击"祝福语💝"标签
echo   b) 选择一个联系人（如：秋月明辉）
echo   c) 在"相关描述"输入框中输入：
echo      "战友情深，多年来一起并肩作战，感谢他的支持和陪伴"
echo   d) 在"指定字数"输入框中输入：100
echo   e) 点击"生成祝福语"按钮
echo   f) 检查生成的内容是否包含"战友"相关内容且字数约100字
echo.

echo 5. 开始监控详细日志（60秒）...
timeout /t 3 /nobreak >nul
echo 监控开始...

"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "timeout 60 hilog | grep -E 'BirthdayReminder.*用户描述的情感|BirthdayReminder.*字左右|BirthdayReminder.*greetingDescription|BirthdayReminder.*targetWordCount|BirthdayReminder.*CallRealAPI'"
