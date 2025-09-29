@echo off
echo === 农历七月二十五生日联系人验证测试 ===
cd /d "D:\data\huawei\birthday_reminder"

echo 当前日期验证：
node "今日农历验证.js"

echo.
echo === 测试步骤 ===
echo 1. 安装最新版本应用
echo 2. 启动应用并记录当前统计数据
echo 3. 点击"今日农历"按钮添加农历七月二十五生日联系人
echo 4. 验证首页统计更新
echo 5. 验证日历界面显示
echo.

echo 1. 安装应用到设备...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" install -r "D:\data\huawei\birthday_reminder\entry\build\default\outputs\default\entry-default-unsigned.hap"

echo.
echo 2. 启动应用...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell am start -n com.bear.birthday_reminder/EntryAbility

echo.
echo === 验证说明 ===
echo.
echo 📝 请在设备上进行以下验证：
echo.
echo 🏠 首页验证：
echo    - 记录当前："总联系人"、"本月"、"本周"、"今日"数量
echo    - 进入联系人页面，点击"今日农历"按钮
echo    - 返回首页查看数据是否更新（今日应该+1）
echo.
echo 📅 日历验证：
echo    - 进入日历页面
echo    - 点击今天日期（9月16日）
echo    - 查看弹窗是否显示新添加的联系人"今日农历测试"
echo.
echo 🔍 调试日志：
echo    - 查看以下窗口的日志输出
echo    - 搜索包含 [Debug] 的农历计算日志
echo    - 确认 daysUntilBirthday 计算为 0
echo.

echo 3. 开始监控日志...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog | findstr "BirthdayReminder Debug 今日农历测试"