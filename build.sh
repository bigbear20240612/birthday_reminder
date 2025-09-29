#!/bin/bash

echo "🚀 Birthday Reminder - HarmonyOS 应用构建脚本"
echo "================================================"

# 检查 Node.js 环境
if ! command -v node &> /dev/null; then
    echo "❌ 错误: 未找到 Node.js，请先安装 Node.js"
    exit 1
fi

# 检查项目文件
if [ ! -f "hvigorw.js" ]; then
    echo "❌ 错误: 未找到 hvigorw.js，请确保在项目根目录中运行"
    exit 1
fi

# 设置执行权限
chmod +x hvigorw.js

echo "📋 Node.js 版本: $(node --version)"
echo "📋 npm 版本: $(npm --version)"
echo ""

# 解析命令行参数
COMMAND=${1:-build}
MODE=${2:-debug}

case $COMMAND in
    "build")
        echo "🔨 开始构建应用..."
        if [ "$MODE" = "release" ]; then
            node hvigorw.js assembleHap --mode release
        else
            node hvigorw.js assembleHap --mode debug
        fi
        ;;
    "clean")
        echo "🧹 清理构建文件..."
        node hvigorw.js clean
        ;;
    "test")
        echo "🧪 运行测试..."
        node hvigorw.js test
        ;;
    "syntax")
        echo "🔍 检查语法..."
        node hvigorw.js assembleHap --mode syntax-check
        ;;
    "help"|"-h"|"--help")
        echo "用法: ./build.sh [命令] [模式]"
        echo ""
        echo "命令:"
        echo "  build     构建应用 (默认)"
        echo "  clean     清理构建文件"
        echo "  test      运行测试"
        echo "  syntax    语法检查"
        echo "  help      显示帮助信息"
        echo ""
        echo "模式:"
        echo "  debug     调试模式 (默认)"
        echo "  release   发布模式"
        echo ""
        echo "示例:"
        echo "  ./build.sh build debug"
        echo "  ./build.sh build release"
        echo "  ./build.sh clean"
        ;;
    *)
        echo "❌ 未知命令: $COMMAND"
        echo "使用 './build.sh help' 查看帮助信息"
        exit 1
        ;;
esac

# 检查构建结果
if [ $? -eq 0 ]; then
    echo ""
    echo "✅ 命令执行成功!"
else
    echo ""
    echo "❌ 命令执行失败!"
    exit 1
fi