# 技术设计文档 - 生日提醒助手

## 文档信息

- **项目名称**: 生日提醒助手 (Birthday Reminder)
- **版本**: v1.0.0
- **平台**: HarmonyOS 5.0.5(17)
- **创建日期**: 2025-09-06
- **文档类型**: 技术设计文档

## 1. 系统概述

### 1.1 项目简介

生日提醒助手是一款基于HarmonyOS平台开发的智能生日管理应用，采用ArkTS语言和ArkUI框架构建。应用提供完整的联系人生日管理、智能提醒、农历转换、AI祝福语生成等功能。

### 1.2 设计目标

- **易用性**: 提供直观、简洁的用户界面
- **可靠性**: 确保数据安全和操作稳定性
- **扩展性**: 模块化设计，便于功能扩展
- **性能**: 优化启动速度和响应时间
- **本地化**: 支持中文农历和传统节日

### 1.3 核心特性

1. **联系人管理**: 完整的CRUD操作，支持批量导入导出
2. **双历法支持**: 精确的公农历转换，覆盖1900-2100年
3. **智能提醒**: 多样化的提醒方式和自定义规则
4. **祝福语生成**: 模板和AI双重生成方式
5. **数据安全**: 本地存储，用户完全控制数据

## 2. 系统架构

### 2.1 整体架构

```
┌─────────────────────────────────────────────────────────┐
│                    Presentation Layer                   │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │
│  │    Pages    │  │ Components  │  │   Styles    │     │
│  └─────────────┘  └─────────────┘  └─────────────┘     │
└─────────────────────────────────────────────────────────┘
                               │
┌─────────────────────────────────────────────────────────┐
│                    Business Layer                       │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │
│  │   Services  │  │   Models    │  │  Validators │     │
│  └─────────────┘  └─────────────┘  └─────────────┘     │
└─────────────────────────────────────────────────────────┘
                               │
┌─────────────────────────────────────────────────────────┐
│                      Data Layer                         │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │
│  │  Database   │  │    Cache    │  │   Storage   │     │
│  └─────────────┘  └─────────────┘  └─────────────┘     │
└─────────────────────────────────────────────────────────┘
                               │
┌─────────────────────────────────────────────────────────┐
│                    Platform Layer                       │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐     │
│  │ HarmonyOS   │  │    APIs     │  │  Hardware   │     │
│  └─────────────┘  └─────────────┘  └─────────────┘     │
└─────────────────────────────────────────────────────────┘
```

### 2.2 模块架构

#### 2.2.1 表示层 (Presentation Layer)

**页面组件 (Pages)**
- `Index.ets`: 应用主页，展示今日生日和即将到来的生日
- `CalendarPage.ets`: 日历视图，显示生日和节日信息
- `GreetingsPage.ets`: 祝福语管理页面
- `SettingsPage.ets`: 应用设置页面
- `contacts/`: 联系人相关页面集合
- `greetings/`: 祝福语相关页面集合

**通用组件 (Components)**
- `AppHeader.ets`: 通用页面头部组件
- `LoadingView.ets`: 加载状态组件
- `EmptyView.ets`: 空状态展示组件
- `BottomTabsComponent.ets`: 底部导航组件

#### 2.2.2 业务层 (Business Layer)

**服务类 (Services)**
- `ContactService.ets`: 联系人业务逻辑
- `GreetingService.ets`: 祝福语业务逻辑
- `LunarService.ets`: 农历相关业务逻辑
- `SettingsService.ets`: 设置管理业务逻辑
- `NotificationService.ets`: 通知服务

**数据模型 (Models)**
- `Contact.ets`: 联系人数据模型
- `Greeting.ets`: 祝福语数据模型
- `LunarDate.ets`: 农历日期数据模型
- `Festival.ets`: 节日数据模型

#### 2.2.3 数据层 (Data Layer)

**数据库服务**
- `DatabaseService.ets`: 关系型数据库操作封装
- `PreferencesService.ets`: 用户偏好设置存储

**缓存机制**
- `CacheManager.ets`: 内存缓存管理
- `LRUCache.ets`: LRU缓存实现

### 2.3 数据流架构

```
User Interaction → Pages → Services → Database/Storage
      ↓              ↑         ↑            ↑
   Events       State      Cache         Data
      ↓              ↑         ↑            ↑
 Event Handlers ← ViewModels ← Services ← Models
```

## 3. 数据库设计

### 3.1 数据库概览

采用HarmonyOS RelationalStore作为主要数据存储方案，结构如下：

### 3.2 表结构设计

#### 3.2.1 联系人表 (contacts)

```sql
CREATE TABLE contacts (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL,
  relation INTEGER NOT NULL,
  birthday_date TEXT NOT NULL,
  birthday_is_lunar INTEGER NOT NULL DEFAULT 0,
  gender INTEGER,
  email TEXT,
  phone TEXT,
  avatar TEXT,
  tags TEXT, -- JSON array
  notes TEXT,
  intimacy_level INTEGER NOT NULL DEFAULT 5,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);

-- 索引
CREATE INDEX idx_contacts_name ON contacts(name);
CREATE INDEX idx_contacts_relation ON contacts(relation);
CREATE INDEX idx_contacts_birthday ON contacts(birthday_date);
```

#### 3.2.2 祝福语表 (greetings)

```sql
CREATE TABLE greetings (
  id TEXT PRIMARY KEY,
  template_id TEXT,
  content TEXT NOT NULL,
  occasion INTEGER NOT NULL,
  style INTEGER NOT NULL,
  tags TEXT, -- JSON array
  is_ai_generated INTEGER NOT NULL DEFAULT 0,
  usage_count INTEGER NOT NULL DEFAULT 0,
  created_at TEXT NOT NULL,
  updated_at TEXT NOT NULL
);
```

#### 3.2.3 祝福语历史表 (greeting_history)

```sql
CREATE TABLE greeting_history (
  id TEXT PRIMARY KEY,
  contact_id TEXT NOT NULL,
  greeting_id TEXT,
  content TEXT NOT NULL,
  method INTEGER NOT NULL,
  sent_at TEXT NOT NULL,
  status INTEGER NOT NULL DEFAULT 1,
  FOREIGN KEY (contact_id) REFERENCES contacts(id) ON DELETE CASCADE
);
```

#### 3.2.4 操作日志表 (operation_logs)

```sql
CREATE TABLE operation_logs (
  id TEXT PRIMARY KEY,
  operation_type TEXT NOT NULL,
  table_name TEXT,
  record_id TEXT,
  old_data TEXT,
  new_data TEXT,
  created_at TEXT NOT NULL
);
```

### 3.3 数据关系图

```
contacts 1:N greeting_history
    │
    └── 一个联系人可以有多条祝福语历史记录
    
greetings 1:N greeting_history
    │
    └── 一个祝福语模板可以被多次使用
```

## 4. 核心算法设计

### 4.1 农历转换算法

#### 4.1.1 算法原理

基于《新编万年历》的农历数据，采用查表法实现公农历互转：

```typescript
class LunarCalendar {
  // 农历数据表 (1900-2100)
  private static readonly LUNAR_DATA: number[] = [
    0x04bd8, 0x04ae0, 0x0a570, // 1900-1902
    // ... 更多数据
  ];
  
  // 农历月份信息编码
  private static readonly LUNAR_MONTH_DAYS = [29, 30];
  
  /**
   * 公历转农历核心算法
   */
  static solarToLunar(year: number, month: number, day: number): LunarDate {
    // 1. 计算距离基准日期的天数
    const baseDate = new Date(1900, 0, 31); // 1900年1月31日
    const targetDate = new Date(year, month - 1, day);
    const totalDays = Math.floor((targetDate.getTime() - baseDate.getTime()) / (24 * 60 * 60 * 1000));
    
    // 2. 遍历农历年份，定位目标年份
    let lunarYear = 1900;
    let tempDays = 0;
    
    while (tempDays < totalDays) {
      const yearDays = this.getLunarYearDays(lunarYear);
      if (tempDays + yearDays > totalDays) break;
      tempDays += yearDays;
      lunarYear++;
    }
    
    // 3. 定位农历月份和日期
    const remainingDays = totalDays - tempDays;
    let lunarMonth = 1;
    let lunarDay = 1;
    let isLeap = false;
    
    // ... 详细的月份和日期计算逻辑
    
    return {
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
      isLeap,
      // ... 其他信息
    };
  }
}
```

#### 4.1.2 性能优化

- **数据预处理**: 将农历数据编码为整数数组，减少存储空间
- **缓存机制**: 对常用的转换结果进行缓存
- **查表优化**: 使用二分查找加速年份定位

### 4.2 生日提醒算法

#### 4.2.1 算法设计

```typescript
class BirthdayReminderAlgorithm {
  /**
   * 计算即将到来的生日
   */
  static getUpcomingBirthdays(contacts: Contact[], days: number): BirthdayContact[] {
    const today = new Date();
    const currentYear = today.getFullYear();
    const results: BirthdayContact[] = [];
    
    for (const contact of contacts) {
      const birthdayDates = this.getBirthdayDatesInYear(contact.birthday, currentYear);
      
      for (const birthdayDate of birthdayDates) {
        const daysUntilBirthday = this.calculateDaysUntil(today, birthdayDate);
        
        if (daysUntilBirthday >= 0 && daysUntilBirthday <= days) {
          const age = this.calculateAge(contact.birthday, birthdayDate);
          results.push({
            contact,
            birthdayDate,
            daysUntilBirthday,
            age
          });
        }
      }
    }
    
    return results.sort((a, b) => a.daysUntilBirthday - b.daysUntilBirthday);
  }
  
  /**
   * 处理农历生日的复杂情况
   */
  private static getBirthdayDatesInYear(birthday: BirthdayInfo, year: number): Date[] {
    if (!birthday.isLunar) {
      // 公历生日
      return [new Date(year, new Date(birthday.date).getMonth(), new Date(birthday.date).getDate())];
    } else {
      // 农历生日，可能有多个对应的公历日期
      return LunarService.getLunarBirthdayInYear(birthday.lunarDate!, year);
    }
  }
}
```

### 4.3 AI祝福语生成算法

#### 4.3.1 模板生成算法

```typescript
class TemplateGreetingGenerator {
  private static readonly TEMPLATES = {
    [GreetingStyle.WARM]: {
      [RelationType.FAMILY]: [
        '亲爱的{name}，{age}岁生日快乐！愿你永远健康快乐！',
        // ... 更多模板
      ],
      // ... 其他关系类型
    },
    // ... 其他风格
  };
  
  static generate(params: GreetingParams): string {
    const templates = this.TEMPLATES[params.style]?.[params.relation] || [];
    const template = templates[Math.floor(Math.random() * templates.length)];
    
    return this.fillTemplate(template, params);
  }
  
  private static fillTemplate(template: string, params: GreetingParams): string {
    return template
      .replace(/{name}/g, params.contactName)
      .replace(/{age}/g, params.age.toString())
      .replace(/{relation}/g, this.getRelationText(params.relation));
  }
}
```

## 5. 性能优化设计

### 5.1 启动性能优化

#### 5.1.1 延迟初始化

```typescript
class LazyInitializationManager {
  private static initialized = new Map<string, boolean>();
  
  static async initializeIfNeeded(service: string): Promise<void> {
    if (this.initialized.get(service)) return;
    
    switch (service) {
      case 'database':
        await DatabaseService.initialize();
        break;
      case 'lunar':
        await LunarService.preloadCache();
        break;
    }
    
    this.initialized.set(service, true);
  }
}
```

#### 5.1.2 资源预加载

```typescript
// 应用启动时预加载核心资源
class ResourcePreloader {
  static async preloadCriticalResources(): Promise<void> {
    await Promise.all([
      this.preloadGreetingTemplates(),
      this.preloadFestivalData(),
      this.preloadCommonImages()
    ]);
  }
}
```

### 5.2 内存优化

#### 5.2.1 对象池模式

```typescript
class DateObjectPool {
  private static pool: Date[] = [];
  private static maxSize = 50;
  
  static acquire(): Date {
    if (this.pool.length > 0) {
      return this.pool.pop()!;
    }
    return new Date();
  }
  
  static release(date: Date): void {
    if (this.pool.length < this.maxSize) {
      date.setTime(0); // 重置
      this.pool.push(date);
    }
  }
}
```

#### 5.2.2 LRU缓存

```typescript
class LRUCache<K, V> {
  private capacity: number;
  private cache = new Map<K, V>();
  
  constructor(capacity: number) {
    this.capacity = capacity;
  }
  
  get(key: K): V | undefined {
    if (this.cache.has(key)) {
      const value = this.cache.get(key)!;
      this.cache.delete(key);
      this.cache.set(key, value); // 移到最后
      return value;
    }
    return undefined;
  }
  
  set(key: K, value: V): void {
    if (this.cache.has(key)) {
      this.cache.delete(key);
    } else if (this.cache.size >= this.capacity) {
      const firstKey = this.cache.keys().next().value;
      this.cache.delete(firstKey);
    }
    this.cache.set(key, value);
  }
}
```

### 5.3 数据库性能优化

#### 5.3.1 连接池管理

```typescript
class DatabaseConnectionPool {
  private static readonly MAX_CONNECTIONS = 5;
  private static connections: relationalStore.RdbStore[] = [];
  private static available: boolean[] = [];
  
  static async acquireConnection(): Promise<relationalStore.RdbStore> {
    for (let i = 0; i < this.connections.length; i++) {
      if (this.available[i]) {
        this.available[i] = false;
        return this.connections[i];
      }
    }
    
    // 创建新连接
    if (this.connections.length < this.MAX_CONNECTIONS) {
      const connection = await this.createConnection();
      this.connections.push(connection);
      this.available.push(false);
      return connection;
    }
    
    // 等待连接释放
    return new Promise(resolve => {
      const check = () => {
        const index = this.available.findIndex(available => available);
        if (index !== -1) {
          this.available[index] = false;
          resolve(this.connections[index]);
        } else {
          setTimeout(check, 10);
        }
      };
      check();
    });
  }
  
  static releaseConnection(connection: relationalStore.RdbStore): void {
    const index = this.connections.indexOf(connection);
    if (index !== -1) {
      this.available[index] = true;
    }
  }
}
```

#### 5.3.2 批量操作优化

```typescript
class BatchOperationOptimizer {
  private static readonly BATCH_SIZE = 100;
  
  static async batchInsert<T>(table: string, records: T[]): Promise<void> {
    const batches = this.splitIntoBatches(records, this.BATCH_SIZE);
    
    for (const batch of batches) {
      await this.executeBatch(table, batch);
    }
  }
  
  private static splitIntoBatches<T>(array: T[], batchSize: number): T[][] {
    const batches: T[][] = [];
    for (let i = 0; i < array.length; i += batchSize) {
      batches.push(array.slice(i, i + batchSize));
    }
    return batches;
  }
}
```

## 6. 安全性设计

### 6.1 数据安全

#### 6.1.1 数据加密

```typescript
class DataEncryption {
  private static readonly ALGORITHM = 'AES-256-GCM';
  
  static async encryptSensitiveData(data: string, key: string): Promise<string> {
    // 使用HarmonyOS的加密API
    const cipher = cryptoFramework.createCipher(this.ALGORITHM);
    await cipher.init(cryptoFramework.CryptoMode.ENCRYPT_MODE, key);
    
    const encryptData = await cipher.doFinal(data);
    return encryptData.toString('base64');
  }
  
  static async decryptSensitiveData(encryptedData: string, key: string): Promise<string> {
    const cipher = cryptoFramework.createCipher(this.ALGORITHM);
    await cipher.init(cryptoFramework.CryptoMode.DECRYPT_MODE, key);
    
    const decryptData = await cipher.doFinal(Buffer.from(encryptedData, 'base64'));
    return decryptData.toString('utf8');
  }
}
```

#### 6.1.2 数据完整性校验

```typescript
class DataIntegrityChecker {
  static generateChecksum(data: any): string {
    const hash = crypto.createHash('sha256');
    hash.update(JSON.stringify(data));
    return hash.digest('hex');
  }
  
  static verifyChecksum(data: any, expectedChecksum: string): boolean {
    const actualChecksum = this.generateChecksum(data);
    return actualChecksum === expectedChecksum;
  }
}
```

### 6.2 输入验证

#### 6.2.1 XSS防护

```typescript
class XSSProtection {
  private static readonly DANGEROUS_CHARS = ['<', '>', '"', "'", '&'];
  
  static sanitizeInput(input: string): string {
    return input.replace(/[<>"'&]/g, (match) => {
      switch (match) {
        case '<': return '&lt;';
        case '>': return '&gt;';
        case '"': return '&quot;';
        case "'": return '&#x27;';
        case '&': return '&amp;';
        default: return match;
      }
    });
  }
}
```

#### 6.2.2 SQL注入防护

```typescript
class SQLInjectionProtection {
  static validateParameter(param: any, type: 'string' | 'number' | 'date'): boolean {
    switch (type) {
      case 'string':
        return typeof param === 'string' && !/[;'"\\]/.test(param);
      case 'number':
        return typeof param === 'number' && !isNaN(param);
      case 'date':
        return param instanceof Date && !isNaN(param.getTime());
      default:
        return false;
    }
  }
}
```

## 7. 错误处理设计

### 7.1 错误分类

```typescript
enum ErrorCategory {
  VALIDATION = 'validation',
  DATABASE = 'database',
  NETWORK = 'network',
  SYSTEM = 'system',
  BUSINESS = 'business'
}

enum ErrorSeverity {
  LOW = 'low',
  MEDIUM = 'medium',
  HIGH = 'high',
  CRITICAL = 'critical'
}
```

### 7.2 错误处理策略

```typescript
class ErrorHandler {
  static handle(error: Error, context?: string): void {
    const errorInfo = this.categorizeError(error);
    
    switch (errorInfo.severity) {
      case ErrorSeverity.CRITICAL:
        this.handleCriticalError(error, context);
        break;
      case ErrorSeverity.HIGH:
        this.handleHighSeverityError(error, context);
        break;
      default:
        this.handleGeneralError(error, context);
        break;
    }
  }
  
  private static handleCriticalError(error: Error, context?: string): void {
    // 记录错误日志
    console.error(`CRITICAL ERROR in ${context}:`, error);
    
    // 尝试恢复操作
    this.attemptRecovery(error);
    
    // 通知用户
    this.showErrorDialog('系统遇到严重错误，正在尝试恢复...');
  }
}
```

## 8. 测试设计

### 8.1 单元测试

```typescript
// ContactService测试示例
describe('ContactService', () => {
  beforeEach(async () => {
    await DatabaseService.initialize();
    await ContactService.clearAllContacts(); // 清理测试数据
  });
  
  it('should create contact successfully', async () => {
    const contactData = {
      name: '测试用户',
      relation: RelationType.FRIEND,
      birthday: { date: '1990-01-01', isLunar: false }
    };
    
    const contact = await ContactService.createContact(contactData);
    
    expect(contact.id).toBeDefined();
    expect(contact.name).toBe('测试用户');
    expect(contact.relation).toBe(RelationType.FRIEND);
  });
  
  it('should validate contact data', async () => {
    const invalidData = { name: '', relation: RelationType.FRIEND };
    
    await expect(ContactService.createContact(invalidData))
      .rejects.toThrow(ValidationError);
  });
});
```

### 8.2 集成测试

```typescript
describe('Birthday Reminder Integration', () => {
  it('should calculate upcoming birthdays correctly', async () => {
    // 准备测试数据
    await ContactService.createContact({
      name: '即将生日的用户',
      birthday: { date: this.getTomorrowDate(), isLunar: false }
    });
    
    // 执行测试
    const upcomingBirthdays = await ContactService.getUpcomingBirthdayContacts(7);
    
    // 验证结果
    expect(upcomingBirthdays).toHaveLength(1);
    expect(upcomingBirthdays[0].daysUntilBirthday).toBe(1);
  });
});
```

## 9. 部署架构

### 9.1 构建流程

```yaml
# 构建配置示例
build:
  stages:
    - validate
    - compile
    - test
    - package
    - sign

validate:
  - lint-check
  - type-check
  - security-scan

compile:
  - arkts-compile
  - resource-compile
  - native-compile

test:
  - unit-test
  - integration-test
  - ui-test

package:
  - create-hap
  - optimize-resources
  - generate-metadata

sign:
  - sign-hap
  - verify-signature
```

### 9.2 版本管理

```typescript
class VersionManager {
  private static readonly VERSION_FILE = 'version.json';
  
  static async getCurrentVersion(): Promise<VersionInfo> {
    const versionData = await this.readVersionFile();
    return {
      major: versionData.major,
      minor: versionData.minor,
      patch: versionData.patch,
      build: versionData.build,
      releaseDate: new Date(versionData.releaseDate)
    };
  }
  
  static async checkForUpdates(): Promise<UpdateInfo | null> {
    // 检查远程版本信息
    const remoteVersion = await this.fetchRemoteVersion();
    const currentVersion = await this.getCurrentVersion();
    
    if (this.isNewerVersion(remoteVersion, currentVersion)) {
      return {
        version: remoteVersion,
        updateUrl: remoteVersion.downloadUrl,
        releaseNotes: remoteVersion.releaseNotes,
        isForced: remoteVersion.isForced
      };
    }
    
    return null;
  }
}
```

## 10. 监控和运维

### 10.1 性能监控

```typescript
class PerformanceMonitor {
  private static metrics = new Map<string, PerformanceMetric>();
  
  static startTimer(operation: string): string {
    const id = `${operation}_${Date.now()}_${Math.random()}`;
    this.metrics.set(id, {
      operation,
      startTime: performance.now(),
      endTime: 0
    });
    return id;
  }
  
  static endTimer(id: string): number {
    const metric = this.metrics.get(id);
    if (!metric) return 0;
    
    metric.endTime = performance.now();
    const duration = metric.endTime - metric.startTime;
    
    // 记录性能数据
    this.recordMetric(metric.operation, duration);
    
    this.metrics.delete(id);
    return duration;
  }
  
  private static recordMetric(operation: string, duration: number): void {
    if (duration > 1000) { // 超过1秒的操作需要关注
      console.warn(`Slow operation detected: ${operation} took ${duration}ms`);
    }
  }
}
```

### 10.2 错误追踪

```typescript
class ErrorTracker {
  private static errorLog: ErrorLogEntry[] = [];
  
  static trackError(error: Error, context?: ErrorContext): void {
    const entry: ErrorLogEntry = {
      id: this.generateErrorId(),
      message: error.message,
      stack: error.stack,
      timestamp: new Date(),
      context,
      severity: this.determineSeverity(error),
      userAgent: this.getUserAgent(),
      userId: this.getCurrentUserId()
    };
    
    this.errorLog.push(entry);
    this.sendErrorReport(entry);
  }
  
  private static sendErrorReport(entry: ErrorLogEntry): void {
    // 发送错误报告到远程服务器（如果用户同意）
    if (SettingsService.isErrorReportingEnabled()) {
      this.uploadErrorReport(entry);
    }
  }
}
```

## 11. 扩展性设计

### 11.1 插件架构

```typescript
interface Plugin {
  name: string;
  version: string;
  initialize(): Promise<void>;
  onContactCreated?(contact: Contact): Promise<void>;
  onBirthdayReminder?(contact: Contact): Promise<void>;
  onGreetingGenerated?(greeting: string, contact: Contact): Promise<string>;
}

class PluginManager {
  private static plugins: Plugin[] = [];
  
  static async registerPlugin(plugin: Plugin): Promise<void> {
    await plugin.initialize();
    this.plugins.push(plugin);
  }
  
  static async triggerEvent(event: string, ...args: any[]): Promise<void> {
    for (const plugin of this.plugins) {
      const handler = (plugin as any)[event];
      if (typeof handler === 'function') {
        await handler.apply(plugin, args);
      }
    }
  }
}
```

### 11.2 API扩展

```typescript
class APIExtensionPoint {
  private static extensions = new Map<string, Function[]>();
  
  static registerExtension(point: string, handler: Function): void {
    if (!this.extensions.has(point)) {
      this.extensions.set(point, []);
    }
    this.extensions.get(point)!.push(handler);
  }
  
  static async executeExtensions(point: string, data: any): Promise<any> {
    const handlers = this.extensions.get(point) || [];
    let result = data;
    
    for (const handler of handlers) {
      result = await handler(result);
    }
    
    return result;
  }
}
```

## 12. 国际化设计

### 12.1 多语言支持架构

```typescript
class I18nManager {
  private static currentLocale = 'zh-CN';
  private static translations = new Map<string, Map<string, string>>();
  
  static async loadLocale(locale: string): Promise<void> {
    if (!this.translations.has(locale)) {
      const translations = await this.fetchTranslations(locale);
      this.translations.set(locale, translations);
    }
    this.currentLocale = locale;
  }
  
  static t(key: string, params?: Record<string, any>): string {
    const localeTranslations = this.translations.get(this.currentLocale);
    let text = localeTranslations?.get(key) || key;
    
    if (params) {
      Object.entries(params).forEach(([param, value]) => {
        text = text.replace(`{{${param}}}`, String(value));
      });
    }
    
    return text;
  }
}
```

### 12.2 本地化农历

```typescript
class LocalizedLunarCalendar {
  private static readonly LOCALIZED_MONTH_NAMES = {
    'zh-CN': ['正月', '二月', '三月', '四月', '五月', '六月', '七月', '八月', '九月', '十月', '十一月', '腊月'],
    'zh-TW': ['正月', '二月', '三月', '四月', '五月', '六月', '七月', '八月', '九月', '十月', '十一月', '臘月'],
    'en-US': ['1st Month', '2nd Month', '3rd Month', '4th Month', '5th Month', '6th Month', '7th Month', '8th Month', '9th Month', '10th Month', '11th Month', '12th Month']
  };
  
  static getLocalizedMonthName(month: number, locale: string = 'zh-CN'): string {
    const names = this.LOCALIZED_MONTH_NAMES[locale] || this.LOCALIZED_MONTH_NAMES['zh-CN'];
    return names[month - 1] || `${month}月`;
  }
}
```

## 结论

本技术设计文档详细描述了生日提醒助手应用的整体架构、核心算法、性能优化、安全性、测试策略等关键技术点。该设计确保了应用的可维护性、可扩展性和高性能，为后续的开发和维护工作提供了坚实的技术基础。

设计的核心特点包括：
1. **模块化架构**: 清晰的分层设计，便于维护和扩展
2. **高性能**: 通过缓存、连接池、批量操作等优化性能
3. **数据安全**: 多层次的安全保护机制
4. **易于测试**: 完善的测试架构和策略
5. **国际化就绪**: 支持多语言和本地化功能

---

*文档版本: 1.0.0*  
*最后更新: 2025-09-06*