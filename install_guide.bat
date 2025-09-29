@echo off
echo ========================================
echo HarmonyOS应用安装指南
echo ========================================

echo.
echo hdc工具未找到，推荐使用DevEco Studio安装

echo.
echo 方案一：DevEco Studio安装（推荐）
echo ========================================
echo 1. 启动DevEco Studio
echo    路径: D:\huawei\devecostudio-windows-5.0.13.230\devecostudio-windows-5.0.13.230\deveco-studio-5.0.13.230.exe
echo.
echo 2. 打开项目
echo    文件 → 打开 → 选择: D:\data\huawei\birthday_reminder
echo.
echo 3. 连接设备
echo    - USB连接HarmonyOS设备
echo    - 设备开启"开发者选项"和"USB调试"
echo.
echo 4. 运行应用
echo    - 点击工具栏"运行"按钮（绿色三角形）
echo    - 或按快捷键 Shift + F10
echo.

echo 方案二：配置hdc工具
echo ========================================
echo 如需使用命令行安装，需要先配置HarmonyOS SDK：
echo.
echo 1. 在DevEco Studio中下载HarmonyOS SDK
echo    工具 → SDK Manager → 下载HarmonyOS SDK
echo.
echo 2. hdc工具通常位于SDK的toolchains目录：
echo    [SDK路径]\toolchains\lib\
echo.
echo 3. 将hdc.exe路径添加到系统PATH环境变量
echo.

echo 方案三：一键安装脚本
echo ========================================
echo 我们已为您准备了完整的HAP文件：
echo 文件位置: entry\build\default\outputs\default\entry-default-unsigned.hap
echo.
echo 您可以通过以下方式安装：
echo - 将HAP文件传输到HarmonyOS设备
echo - 在设备上直接安装（需开启"未知来源应用安装"）
echo.

echo ========================================
echo 推荐操作步骤
echo ========================================
echo 1. 双击启动DevEco Studio
echo 2. 打开我们的项目目录
echo 3. 连接HarmonyOS设备
echo 4. 点击运行按钮
echo.
echo 这是最简单、最可靠的安装方式！
echo.

echo 启动DevEco Studio...
start "" "D:\huawei\devecostudio-windows-5.0.13.230\devecostudio-windows-5.0.13.230\deveco-studio-5.0.13.230.exe"

echo.
pause