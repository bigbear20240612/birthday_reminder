@echo off
chcp 65001 >nul
echo ========================================
echo 增强型祝福语生成功能验证测试
echo ========================================
echo.

echo 1. 检查应用运行状态
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell ps | findstr birthday_reminder
echo.

echo 2. 清理日志缓存
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x
echo.

echo 3. 检查AI服务配置状态
echo 查看AI配置相关日志...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog | grep -E 'BirthdayReminder.*AI.*configured|BirthdayReminder.*Model.*config|BirthdayReminder.*zhipu|BirthdayReminder.*SimpleAIService'" | head -10
echo.

echo 4. 检查新功能相关代码是否被调用
echo 监控祝福语生成相关日志...
echo 请在应用中进行以下操作：
echo.
echo   【操作步骤】：
echo   a) 打开应用，点击"祝福语💝"标签
echo   b) 选择一个联系人（如：秋月明辉）
echo   c) 在"相关描述"框中输入：
echo      "感谢他一直以来的支持和陪伴，希望他身体健康，工作顺利"
echo   d) 在"指定字数"框中输入：120
echo   e) 点击"生成祝福语"按钮
echo   f) 观察生成结果并重复操作2-3次
echo.

echo 5. 开始实时监控日志（30秒）...
timeout /t 5 /nobreak >nul
echo 监控开始...

"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "timeout 30 hilog | grep -E 'BirthdayReminder.*generateGreeting|BirthdayReminder.*CallRealAPI|BirthdayReminder.*用户描述|BirthdayReminder.*字左右|BirthdayReminder.*生成标识|BirthdayReminder.*多样性'"