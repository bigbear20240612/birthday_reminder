#!/usr/bin/env node

const path = require('path');
const fs = require('fs');

// 获取项目根目录
const projectRoot = process.cwd();

// 尝试查找hvigor模块
const hvigorPath = path.join(projectRoot, 'node_modules', '@ohos', 'hvigor', 'bin', 'hvigor.js');
const localHvigorPath = path.join(projectRoot, 'oh_modules', '@ohos', 'hvigor', 'bin', 'hvigor.js');

let hvigorModule;
if (fs.existsSync(hvigorPath)) {
    hvigorModule = require(hvigorPath);
} else if (fs.existsSync(localHvigorPath)) {
    hvigorModule = require(localHvigorPath);
} else {
    console.error('Error: Hvigor not found. Please run npm install or ohpm install');
    process.exit(1);
}

// 创建 Hvigor 实例并运行命令
const hvigor = new hvigorModule();
const args = process.argv.slice(2);

async function runCommand() {
  try {
    if (args.length === 0) {
      console.log('Usage: hvigorw [command] [options]');
      console.log('Commands:');
      console.log('  assembleHap    Build HAP package');
      console.log('  clean          Clean build files');
      console.log('  test           Run tests');
      console.log('  --help         Show help');
      return;
    }

    const command = args[0];
    
    switch (command) {
      case 'assembleHap':
        const mode = args.includes('--mode release') ? 'release' : 'debug';
        await hvigor.assembleHap({ mode });
        break;
      case 'clean':
        await hvigor.clean();
        break;
      case 'test':
        await hvigor.test();
        break;
      case '--help':
      case '-h':
        console.log('Hvigor - HarmonyOS Build Tool');
        console.log('');
        console.log('Usage: hvigorw [command] [options]');
        console.log('');
        console.log('Commands:');
        console.log('  assembleHap    Build HAP package');
        console.log('  clean          Clean build files');
        console.log('  test           Run tests');
        console.log('');
        console.log('Options:');
        console.log('  --mode <mode>  Build mode (debug|release)');
        console.log('  --help         Show this help message');
        break;
      default:
        console.error(`Unknown command: ${command}`);
        console.log('Use --help to see available commands');
        process.exit(1);
    }
  } catch (error) {
    console.error('Command execution failed:', error.message);
    process.exit(1);
  }
}

runCommand();