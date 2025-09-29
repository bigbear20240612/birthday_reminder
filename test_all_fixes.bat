@echo off
echo ============================================
echo 测试所有修复的功能
echo ============================================
echo.

echo 1. 强制关闭应用
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell am force-stop com.bear.birthday_reminder

echo.
echo 2. 清除hilog
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x

echo.
echo 3. 启动应用
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell aa start -a EntryAbility -b com.bear.birthday_reminder

echo.
echo 4. 等待应用启动...
timeout /t 3 > nul

echo.
echo ============================================
echo 功能验证清单：
echo.
echo ✅ 1. 首页统计显示修复
echo    - 首页应该显示纪念日和代办事项统计卡片
echo    - 联系人页面不应该显示纪念日和代办事项统计
echo.
echo ✅ 2. 日历点击弹窗修复
echo    - 切换到日历页面
echo    - 点击任意有效日期
echo    - 应该弹出日期操作面板，包含：
echo      * 日期信息显示
echo      * 🎉 添加纪念日 按钮（红色）
echo      * 📝 添加代办 按钮（绿色）
echo.
echo ✅ 3. 纪念日和代办功能完整性
echo    - 点击添加纪念日按钮应该弹出完整的纪念日添加对话框
echo    - 点击添加代办按钮应该弹出完整的代办事项添加对话框
echo    - 对话框应该包含所有必要的表单字段
echo.
echo 📱 测试步骤：
echo 1. 启动应用后，查看首页是否显示纪念日和代办事项统计
echo 2. 切换到联系人页面，确认不显示纪念日和代办统计
echo 3. 切换到日历页面，点击任意日期验证弹窗
echo 4. 测试添加纪念日和代办事项的对话框功能
echo ============================================
echo.

echo 5. 监控应用日志（Ctrl+C停止）:
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog | grep BirthdayReminder"