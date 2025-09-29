@echo off
chcp 65001 >nul
echo ========================================
echo AI祝福语生成直接测试
echo ========================================
echo.

echo 【测试步骤】
echo 1. 打开应用，点击"祝福语💝"标签
echo 2. 选择联系人：秋月明辉
echo 3. 输入描述：战友情深，多年来一起并肩作战，感谢他的支持和陪伴
echo 4. 输入字数：100
echo 5. 点击"生成祝福语"按钮
echo.

echo 【API配置】
echo API密钥已配置：038135b3e23e4c0cb88f0ccd4befe7e5.HVgaTCspjkmb1bUd
echo API地址：https://open.bigmodel.cn/api/paas/v4/chat/completions
echo 模型：glm-4-flash
echo.

echo 现在请执行测试步骤，我将检查结果...
echo.

"D:\huawei\commandline-tools-windows-x64-5.0.13.230\command-line-tools\sdk\default\openharmony\toolchains\hdc.exe" shell "hilog -T BirthdayReminder"