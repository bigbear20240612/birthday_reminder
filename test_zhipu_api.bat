@echo off
chcp 65001 >nul
echo ========================================
echo 智谱AI API密钥连通性测试
echo ========================================
echo.

echo 测试信息：
echo API密钥：038135b3e23e4c0cb88f0ccd4befe7e5.HVgaTCspjkmb1bUd
echo API端点：https://open.bigmodel.cn/api/paas/v4/chat/completions
echo 模型：glm-4-flash
echo.

echo 1. 启动应用
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder

echo.
echo 2. 清理日志
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x

echo.
echo 3. 请在应用中执行以下测试：
echo    - 点击"祝福语💝"标签
echo    - 选择联系人：秋月明辉
echo    - 在"相关描述"输入：测试连通性
echo    - 在"指定字数"输入：50
echo    - 点击"生成祝福语"按钮
echo.

echo 4. 等待API调用完成（30秒）
timeout /t 30 /nobreak >nul

echo.
echo 5. 检查API调用结果...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog | grep -E 'BirthdayReminder.*CallRealAPI|BirthdayReminder.*API call successful|BirthdayReminder.*API call failed|BirthdayReminder.*HTTP.*404|BirthdayReminder.*HTTP.*200'"