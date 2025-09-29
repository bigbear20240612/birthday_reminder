@echo off
echo ========================================
echo 生日提醒应用安装脚本 v2.0
echo ========================================

set HDC_PATH="D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe"
set HAP_FILE="D:\data\huawei\birthday_reminder\entry\build\default\outputs\default\entry-default-unsigned.hap"

echo.
echo 🔍 检查安装文件...
if exist %HAP_FILE% (
    echo ✅ HAP文件存在: entry\build\default\outputs\default\entry-default-unsigned.hap
) else (
    echo ❌ HAP文件不存在，请先运行构建
    echo    运行: debug_database.bat
    pause
    exit /b 1
)

if exist %HDC_PATH% (
    echo ✅ HDC工具找到: %HDC_PATH%
) else (
    echo ❌ HDC工具未找到，请使用DevEco Studio安装
    goto :deveco_install
)

echo.
echo 📱 检查设备连接...
%HDC_PATH% list targets
if %errorlevel% neq 0 (
    echo.
    echo ❌ 未检测到HarmonyOS设备
    echo.
    echo 请确保：
    echo 1. HarmonyOS设备已通过USB连接到电脑
    echo 2. 设备已开启"开发者选项"
    echo 3. 设备已开启"USB调试"
    echo 4. 设备已信任此电脑（首次连接会弹出提示）
    echo.
    echo 设备设置路径：设置 → 系统和更新 → 开发者选项 → USB调试
    echo.
    pause
    echo.
    echo 🔄 再次检查设备连接...
    %HDC_PATH% list targets
    if %errorlevel% neq 0 (
        goto :deveco_install
    )
)

echo.
echo 🚀 开始安装应用...
echo 正在安装: entry-default-unsigned.hap
%HDC_PATH% install %HAP_FILE%

if %errorlevel% equ 0 (
    echo.
    echo ✅ 应用安装成功！
    echo.
    echo 🎯 启动应用...
    %HDC_PATH% shell am start -n com.bear.birthday_reminder/EntryAbility

    echo.
    echo ========================================
    echo 🎉 安装完成！
    echo ========================================
    echo.
    echo 应用现在应该在设备上启动并显示：
    echo ✅ 首页统计: "共 10 位联系人"
    echo ✅ 联系人列表: 完整的10位联系人
    echo ✅ 农历标签: 4位农历生日联系人带"农历"标签
    echo ✅ 传统节日: 春节、中秋、端午节生日示例
    echo.
    echo 🌟 特色功能验证：
    echo 1. 点击联系人页面，查看是否显示10位联系人
    echo 2. 查看农历生日联系人（吴奶奶、刘老爷等）是否有"农历"标签
    echo 3. 尝试添加新的农历生日联系人
    echo 4. 在日历页面查看生日标记
    echo.
    echo ========================================

) else (
    echo.
    echo ❌ 应用安装失败
    echo.
    echo 可能的原因：
    echo 1. 设备存储空间不足
    echo 2. 应用权限设置问题
    echo 3. 设备系统版本不兼容
    echo.
    echo 请尝试DevEco Studio安装方式
    goto :deveco_install
)

echo.
pause
exit /b 0

:deveco_install
echo.
echo ========================================
echo 💡 DevEco Studio安装方式（推荐）
echo ========================================
echo.
echo 如果命令行安装遇到问题，推荐使用DevEco Studio：
echo.
echo 1. 启动DevEco Studio
echo    "D:\huawei\devecostudio-windows-5.0.13.230\devecostudio-windows-5.0.13.230\deveco-studio-5.0.13.230.exe"
echo.
echo 2. 打开项目
echo    文件 → 打开 → 选择: D:\data\huawei\birthday_reminder
echo.
echo 3. 连接HarmonyOS设备（USB调试模式）
echo.
echo 4. 点击"运行"按钮或按 Shift+F10
echo.
echo 这种方式更稳定，支持实时调试！
echo.

set /p choice="是否现在启动DevEco Studio? (y/n): "
if /i "%choice%"=="y" (
    echo 正在启动DevEco Studio...
    start "" "D:\huawei\devecostudio-windows-5.0.13.230\devecostudio-windows-5.0.13.230\deveco-studio-5.0.13.230.exe"
)

echo.
pause