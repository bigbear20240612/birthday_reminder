@echo off
chcp 65001 >nul
echo 🚀 Birthday Reminder - HarmonyOS 应用构建脚本
echo ================================================

REM 检查 Node.js 环境
node --version >nul 2>&1
if errorlevel 1 (
    echo ❌ 错误: 未找到 Node.js，请先安装 Node.js
    pause
    exit /b 1
)

REM 检查项目文件
if not exist "hvigorw.js" (
    echo ❌ 错误: 未找到 hvigorw.js，请确保在项目根目录中运行
    pause
    exit /b 1
)

echo 📋 Node.js 版本:
node --version
echo 📋 npm 版本:
npm --version
echo.

REM 解析命令行参数
set "COMMAND=%~1"
if "%COMMAND%"=="" set "COMMAND=build"
set "MODE=%~2"
if "%MODE%"=="" set "MODE=debug"

if "%COMMAND%"=="build" (
    echo 🔨 开始构建应用...
    if "%MODE%"=="release" (
        node hvigorw.js assembleHap --mode release
    ) else (
        node hvigorw.js assembleHap --mode debug
    )
) else if "%COMMAND%"=="clean" (
    echo 🧹 清理构建文件...
    node hvigorw.js clean
) else if "%COMMAND%"=="test" (
    echo 🧪 运行测试...
    node hvigorw.js test
) else if "%COMMAND%"=="syntax" (
    echo 🔍 检查语法...
    node hvigorw.js assembleHap --mode syntax-check
) else if "%COMMAND%"=="help" (
    echo 用法: build.bat [命令] [模式]
    echo.
    echo 命令:
    echo   build     构建应用 ^(默认^)
    echo   clean     清理构建文件
    echo   test      运行测试
    echo   syntax    语法检查
    echo   help      显示帮助信息
    echo.
    echo 模式:
    echo   debug     调试模式 ^(默认^)
    echo   release   发布模式
    echo.
    echo 示例:
    echo   build.bat build debug
    echo   build.bat build release
    echo   build.bat clean
) else (
    echo ❌ 未知命令: %COMMAND%
    echo 使用 'build.bat help' 查看帮助信息
    pause
    exit /b 1
)

REM 检查执行结果
if errorlevel 1 (
    echo.
    echo ❌ 命令执行失败!
    pause
    exit /b 1
) else (
    echo.
    echo ✅ 命令执行成功!
    pause
)