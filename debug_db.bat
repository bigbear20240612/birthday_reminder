@echo off
echo Starting birthday reminder app with debug logging...
echo Please check console for database operations...

REM 构建并运行应用
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\bin\hvigorw.bat" assembleHap
if %ERRORLEVEL% NEQ 0 (
    echo Build failed!
    pause
    exit /b 1
)

echo Build successful! HAP file created at:
echo D:\data\huawei\birthday_reminder\entry\build\default\outputs\default\entry-default-unsigned.hap
echo.
echo To install and run:
echo 1. Open DevEco Studio
echo 2. Load this project
echo 3. Connect HarmonyOS device
echo 4. Run the application
echo.
echo The console will show database operations including:
echo - Database initialization
echo - Sample data insertion
echo - Data loading for each page
echo.
pause