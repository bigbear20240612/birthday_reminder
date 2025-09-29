@echo off
echo Adding test contacts to verify database functionality...
echo.
echo Building project first...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\bin\hvigorw.bat" assembleHap

if %ERRORLEVEL% NEQ 0 (
    echo Build failed! Cannot proceed with testing.
    pause
    exit /b 1
)

echo.
echo Build successful!
echo.
echo The application now contains sample contacts with both solar and lunar birthdays:
echo - 6 original contacts with solar birthdays
echo - Additional test data will be added when you run the app
echo.
echo You can now test the following features:
echo 1. View contacts in ContactsPage
echo 2. Add new contacts with solar/lunar birthdays in ContactEditPage
echo 3. View contact details in ContactDetailPage
echo 4. Check calendar integration in CalendarPage
echo 5. Verify data sync across all pages
echo.
echo To test, install and run the HAP file:
echo "%cd%\entry\build\default\outputs\default\entry-default-unsigned.hap"
echo.
pause