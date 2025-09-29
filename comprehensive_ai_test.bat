@echo off
chcp 65001 >nul
echo =====================================
echo 综合AI功能验证测试
echo =====================================
echo.

echo 正在清理日志并准备监控...
"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell hilog -x
echo.

echo 【测试配置信息】
echo API URL: https://open.bigmodel.cn/api/paas/v4/chat/completions
echo API Key: 038135b3e23e4c0cb88f0ccd4befe7e5.HVgaTCspjkmb1bUd
echo 模型: glm-4-flash
echo.

echo 【测试步骤】
echo 1. 在应用中点击"祝福语💝"标签
echo 2. 选择联系人：秋月明辉
echo 3. 输入相关描述：战友情深，多年来一起并肩作战，感谢他的支持和陪伴
echo 4. 输入指定字数：100
echo 5. 点击"生成祝福语"按钮
echo.

echo 开始监控所有相关日志（等待用户操作）...
echo 请现在执行上述步骤，监控将持续运行...
echo.

"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog | grep BirthdayReminder"
