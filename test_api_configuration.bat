@echo off
chcp 65001 >nul
echo ========================================
echo API配置和功能完整性测试
echo ========================================
echo.

echo 1. 清理日志并启动应用
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder
echo.

echo 2. 配置API信息（请手动在应用中设置）
echo   请在应用设置中配置：
echo   - API URL: https://open.bigmodel.cn/api/paas/v4/chat/completions
echo   - API密钥: 038135b3e23e4c0cb88f0ccd4befe7e5.HVgaTCspjkmb1bUd
echo   - 模型: glm-4-flash
echo.

echo 3. 测试步骤
echo   请在应用中执行以下操作：
echo   a) 点击"祝福语💝"标签
echo   b) 选择联系人：秋月明辉
echo   c) 在"相关描述"输入：战友情深，多年来一起并肩作战，感谢他的支持
echo   d) 在"指定字数"输入：100
echo   e) 点击"生成祝福语"按钮
echo.

echo 4. 开始监控API调用和提示词构建（60秒）...
timeout /t 5 /nobreak >nul

"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "timeout 60 hilog | grep -E 'BirthdayReminder.*CallRealAPI|BirthdayReminder.*Complete constructed prompt|BirthdayReminder.*greetingDescription|BirthdayReminder.*targetWordCount|BirthdayReminder.*API call.*success|BirthdayReminder.*Generated content'"
