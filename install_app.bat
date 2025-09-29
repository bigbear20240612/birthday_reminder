@echo off
echo ========================================
echo 生日提醒应用安装脚本
echo ========================================

set HAP_FILE="D:\data\huawei\birthday_reminder\entry\build\default\outputs\default\entry-default-unsigned.hap"

echo.
echo 检查HAP文件...
if exist %HAP_FILE% (
    echo ✅ HAP文件存在: %HAP_FILE%
) else (
    echo ❌ HAP文件不存在，请先运行构建
    pause
    exit /b 1
)

echo.
echo 检查设备连接...
where hdc >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ hdc工具未找到，请配置HarmonyOS开发环境
    echo 请使用DevEco Studio进行安装
    goto :manual_install
)

echo 正在检查设备连接状态...
hdc list targets
if %errorlevel% neq 0 (
    echo ❌ 未检测到HarmonyOS设备
    echo 请确保设备已连接并开启USB调试
    goto :manual_install
)

echo.
echo 开始安装HAP文件...
hdc install %HAP_FILE%
if %errorlevel% equ 0 (
    echo ✅ 应用安装成功！
    echo.
    echo 启动应用...
    hdc shell am start -n com.bear.birthday_reminder/EntryAbility
    echo.
    echo ========================================
    echo 安装完成！
    echo ========================================
    echo 应用现在应该显示10位联系人
    echo 包含6位公历生日和4位农历生日联系人
    echo 农历联系人将显示"农历"标签
    echo ========================================
) else (
    echo ❌ 应用安装失败
    goto :manual_install
)

echo.
pause
exit /b 0

:manual_install
echo.
echo ========================================
echo 手动安装指南
echo ========================================
echo 1. 启动DevEco Studio
echo 2. 打开项目目录: D:\data\huawei\birthday_reminder
echo 3. 连接HarmonyOS设备
echo 4. 点击"运行"按钮或按 Shift+F10
echo.
echo HAP文件路径: %HAP_FILE%
echo.
pause