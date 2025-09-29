@echo off
chcp 65001 >nul
echo 🚀 生日提醒应用 - HAP文件安装脚本
echo ================================================

echo 📁 生成的HAP文件位置:
echo D:\data\huawei\birthday_reminder\entry\build\default\outputs\default\entry-default-unsigned.hap
echo.

echo 🔧 请选择安装方式:
echo 1. 使用DevEco Studio (推荐)
echo 2. 手动传输安装
echo 3. 查看详细指南
echo.

set /p choice=请输入选择 (1-3): 

if "%choice%"=="1" goto deveco_method
if "%choice%"=="2" goto manual_method
if "%choice%"=="3" goto show_guide
goto invalid_choice

:deveco_method
echo.
echo 📱 DevEco Studio 安装方法:
echo.
echo 1. 打开 DevEco Studio
echo    路径: D:\huawei\devecostudio-windows-5.0.13.230\devecostudio-windows-5.0.13.230\deveco-studio-5.0.13.230.exe
echo.
echo 2. 打开项目: D:\data\huawei\birthday_reminder
echo.
echo 3. 连接HarmonyOS设备 (确保开启开发者模式)
echo.
echo 4. 点击运行按钮或按 Shift+F10
echo.
echo 5. 验证2025年9月9日显示为"七月十八"
echo.
pause
goto end

:manual_method
echo.
echo 📲 手动安装方法:
echo.
echo 1. 传输HAP文件到设备:
echo    文件: entry-default-unsigned.hap
echo    位置: D:\data\huawei\birthday_reminder\entry\build\default\outputs\default\
echo.
echo 2. 传输方式:
echo    - USB数据线连接
echo    - 蓝牙传输
echo    - 云存储同步
echo.
echo 3. 在设备上安装:
echo    - 打开文件管理器
echo    - 找到HAP文件
echo    - 点击安装
echo.
echo 4. 验证农历显示:
echo    - 打开应用
echo    - 查看2025年9月9日
echo    - 确认显示"七月十八"
echo.
pause
goto end

:show_guide
echo.
echo 📖 详细安装指南:
echo.
echo 📁 HAP文件位置:
echo D:\data\huawei\birthday_reminder\entry\build\default\outputs\default\entry-default-unsigned.hap
echo.
echo 🔄 推荐步骤:
echo 1. 卸载旧版本应用
echo 2. 重启设备
echo 3. 安装新HAP文件
echo 4. 清除应用数据(如果需要)
echo 5. 验证农历校准结果
echo.
echo ✅ 验证清单:
echo - [ ] 2025年9月9日显示"七月十八"
echo - [ ] 应用启动正常
echo - [ ] 所有功能可用
echo - [ ] 数据保存正常
echo.
echo 🔧 如果遇到问题:
echo - 检查设备连接
echo - 确保开发者模式已开启
echo - 清理设备存储空间
echo - 重启设备
echo.
pause
goto end

:invalid_choice
echo ❌ 无效选择，请重新运行脚本
pause
goto end

:end
echo.
echo 🎉 安装完成后，您应该看到2025年9月9日显示为"七月十八"！
echo 📞 如需帮助，请查看 HAP_INSTALLATION_GUIDE.md 文件
echo.