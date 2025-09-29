# 生日提醒助手 🎂

> 基于HarmonyOS的智能生日提醒应用，支持农历转换、AI祝福语生成、智能提醒等功能

## 📱 应用介绍

生日提醒助手是一款专为HarmonyOS设计的生日管理应用，帮助您记住重要人物的生日，并在合适的时间发送个性化祝福。应用支持公历、农历双历法，内置丰富的节日数据库，并集成AI大模型生成个性化祝福语。

### ✨ 核心特性

- 🗓️ **双历法支持**: 完整支持公历和农历，覆盖1900-2100年
- 🤖 **AI祝福语**: 集成大模型API，生成个性化祝福内容
- 📊 **智能提醒**: 多种提醒方式，可自定义提醒时间
- 🎨 **精美界面**: 遵循HarmonyOS设计规范，支持深色模式
- 📤 **数据管理**: 支持导入导出、备份恢复功能
- 🔄 **农历转换**: 精确的公农历相互转换工具

## 🏗️ 技术架构

- **开发平台**: HarmonyOS 5.0.5(17)
- **开发语言**: ArkTS (基于TypeScript)
- **UI框架**: ArkUI 声明式开发
- **应用模型**: Stage模型
- **数据存储**: 关系型数据库 (RelationalStore)
- **构建工具**: Hvigor

## 📂 项目结构

```
birthday_reminder/
├── entry/                          # 主模块
│   ├── src/main/
│   │   ├── ets/                    # ArkTS源码
│   │   │   ├── entryability/       # 应用入口
│   │   │   ├── pages/              # 页面
│   │   │   │   ├── Index.ets       # 首页
│   │   │   │   ├── CalendarPage.ets # 日历页面
│   │   │   │   ├── GreetingsPage.ets # 祝福页面
│   │   │   │   ├── SettingsPage.ets # 设置页面
│   │   │   │   ├── contacts/       # 联系人相关页面
│   │   │   │   └── greetings/      # 祝福语相关页面
│   │   │   ├── services/           # 业务服务层
│   │   │   │   ├── data/          # 数据服务
│   │   │   │   ├── greeting/      # 祝福语服务
│   │   │   │   ├── lunar/         # 农历服务
│   │   │   │   ├── settings/      # 设置服务
│   │   │   │   └── storage/       # 存储服务
│   │   │   ├── common/            # 公共模块
│   │   │   │   ├── constants/     # 常量
│   │   │   │   ├── types/         # 类型定义
│   │   │   │   ├── utils/         # 工具类
│   │   │   │   └── data/          # 数据模块
│   │   │   └── components/        # 通用组件
│   │   └── resources/             # 资源文件
│   └── build-profile.json5        # 构建配置
├── build-profile.json5            # 项目构建配置
├── hvigor/                        # Hvigor构建脚本
├── oh-package.json5               # 包管理配置
└── CLAUDE.md                      # 项目开发文档
```

## 🚀 快速开始

### 环境要求

- DevEco Studio 5.0.3.500+
- HarmonyOS SDK API 12+
- Node.js 18.0.0+

### 安装步骤

1. **克隆项目**
   ```bash
   git clone [项目地址]
   cd birthday_reminder
   ```

2. **安装依赖**
   ```bash
   ohpm install
   ```

3. **构建项目**
   ```bash
   # 开发版本
   hvigorw assembleHap --mode debug
   
   # 发布版本
   hvigorw assembleHap --mode release
   ```

4. **运行应用**
   - 在DevEco Studio中打开项目
   - 选择目标设备或模拟器
   - 点击运行按钮

## 🎯 主要功能

### 1. 联系人管理
- **添加联系人**: 支持详细信息录入，包括生日、关系、偏好等
- **编辑联系人**: 完整的联系人信息编辑功能
- **批量导入**: 支持CSV、Excel等格式的批量导入
- **智能搜索**: 支持按姓名、关系等条件搜索筛选

### 2. 生日提醒
- **智能计算**: 自动计算年龄、距离生日天数等
- **多种提醒**: 支持推送通知、短信、邮件等提醒方式
- **农历支持**: 完整支持农历生日的计算和提醒
- **倒计时**: 实时显示距离生日的倒计时

### 3. 日历视图
- **月历展示**: 清晰的月历界面，标注生日和节日
- **节日信息**: 内置丰富的中国传统节日和国际节日
- **二十四节气**: 完整的二十四节气信息
- **农历显示**: 支持农历日期的显示和查看

### 4. 祝福语生成
- **模板祝福**: 内置多种风格的祝福语模板
- **AI生成**: 集成大模型API，生成个性化祝福语
- **多场合支持**: 生日、节日、纪念日等多种场合
- **历史记录**: 保存祝福语发送历史

### 5. 设置配置
- **通知设置**: 自定义提醒时间、方式等
- **主题设置**: 支持浅色/深色主题切换
- **数据管理**: 导入导出、备份恢复功能
- **API配置**: 大模型API接口配置

## 🛠️ 开发指南

### 代码风格
- 使用TypeScript严格模式
- 遵循ArkTS编码规范
- 采用ESLint代码检查

### 构建命令
```bash
# 清理构建
hvigorw clean

# 调试构建
hvigorw assembleHap --mode debug

# 发布构建
hvigorw assembleHap --mode release

# 运行测试
hvigorw test
```

### 目录说明
- `pages/`: 存放所有页面文件
- `services/`: 业务逻辑服务层
- `common/`: 公共工具和类型定义
- `components/`: 可复用组件
- `resources/`: 静态资源文件

## 📊 核心技术实现

### 农历转换算法
```typescript
// 公历转农历示例
const lunarDate = LunarCalendar.solarToLunar(2024, 3, 12);
console.log(lunarDate); // { year: 2024, month: 2, day: 15, ... }
```

### 智能祝福语生成
```typescript
// AI祝福语生成示例
const greeting = await GreetingService.generateAIGreeting({
  contactName: '张三',
  relation: '朋友',
  occasion: 'birthday',
  style: 'warm'
});
```

### 数据库操作
```typescript
// 联系人数据操作示例
const contact = await ContactService.createContact({
  name: '张三',
  birthday: { date: '1999-03-12', isLunar: false },
  relation: RelationType.FRIEND
});
```

## 🧪 测试

### 单元测试
```bash
# 运行所有测试
hvigorw test

# 运行特定测试文件
hvigorw test --testPathPattern ContactService
```

### 测试覆盖率
- 工具类: 95%+
- 服务类: 90%+
- 页面组件: 85%+

## 📦 部署

### 本地部署
1. 使用DevEco Studio直接运行
2. 通过USB连接真机调试
3. 使用HarmonyOS模拟器测试

### 发布部署
1. 构建发布版本HAP包
2. 通过HarmonyOS应用市场发布
3. 支持OTA在线更新

## 🤝 贡献指南

1. Fork本项目
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 创建Pull Request

### 代码贡献要求
- 遵循项目编码规范
- 添加必要的单元测试
- 更新相关文档
- 通过CI/CD检查

## 📄 许可证

本项目采用 MIT 许可证 - 查看 [LICENSE](LICENSE) 文件了解详情

## 🙏 致谢

- HarmonyOS开发团队提供的优秀开发平台
- 开源社区提供的农历算法参考
- 所有贡献代码和建议的开发者

## 📞 联系我们

- **项目主页**: [GitHub地址]
- **问题反馈**: [Issues页面]
- **开发文档**: [Wiki页面]
- **API文档**: [API文档地址]

## 🔄 更新日志

### v1.0.0 (2025-09-06)
- ✅ 完整的联系人管理功能
- ✅ 农历转换和生日计算
- ✅ AI祝福语生成功能
- ✅ 日历视图和节日提醒
- ✅ 数据导入导出功能
- ✅ 完整的设置配置系统

---

⭐ 如果这个项目对您有帮助，请给我们一个星标！

📱 让我们一起让重要的日子不再被遗忘！