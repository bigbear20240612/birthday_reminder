# API 文档 - 生日提醒助手

## 概述

本文档描述了生日提醒助手应用的核心API接口，包括服务类、工具类和数据模型的详细使用说明。

## 目录

- [数据服务 API](#数据服务-api)
- [农历服务 API](#农历服务-api)
- [祝福语服务 API](#祝福语服务-api)
- [设置服务 API](#设置服务-api)
- [工具类 API](#工具类-api)
- [数据类型定义](#数据类型定义)

## 数据服务 API

### ContactService

联系人数据管理服务，提供完整的CRUD操作。

#### 方法列表

```typescript
class ContactService {
  // 创建新联系人
  static async createContact(contact: ContactCreate): Promise<Contact>
  
  // 更新联系人信息
  static async updateContact(id: string, contact: ContactUpdate): Promise<boolean>
  
  // 删除联系人
  static async deleteContact(id: string): Promise<boolean>
  
  // 根据ID获取联系人
  static async getContactById(id: string): Promise<Contact | null>
  
  // 获取所有联系人
  static async getAllContacts(): Promise<Contact[]>
  
  // 搜索联系人
  static async searchContacts(query: string): Promise<Contact[]>
  
  // 根据关系筛选联系人
  static async getContactsByRelation(relation: RelationType): Promise<Contact[]>
  
  // 获取即将到来的生日
  static async getUpcomingBirthdayContacts(days: number = 7): Promise<BirthdayContact[]>
  
  // 获取今日生日
  static async getTodayBirthdayContacts(): Promise<BirthdayContact[]>
  
  // 导入联系人数据
  static async importContacts(data: ContactImportData[]): Promise<ImportResult>
  
  // 导出联系人数据
  static async exportContacts(): Promise<ContactExportData[]>
}
```

#### 使用示例

```typescript
// 创建新联系人
const newContact = await ContactService.createContact({
  name: '张三',
  relation: RelationType.FRIEND,
  birthday: {
    date: '1990-03-15',
    isLunar: false
  },
  gender: Gender.MALE,
  email: 'zhangsan@example.com',
  phone: '13800138000'
});

// 搜索联系人
const results = await ContactService.searchContacts('张');

// 获取即将生日的联系人
const upcomingBirthdays = await ContactService.getUpcomingBirthdayContacts(7);
```

### DatabaseService

数据库底层服务，管理RelationalStore操作。

```typescript
class DatabaseService {
  // 初始化数据库
  static async initialize(): Promise<void>
  
  // 执行查询
  static async query(sql: string, params?: any[]): Promise<relationalStore.ResultSet>
  
  // 执行更新
  static async execute(sql: string, params?: any[]): Promise<number>
  
  // 批量执行
  static async executeBatch(operations: DatabaseOperation[]): Promise<void>
  
  // 关闭数据库
  static async close(): Promise<void>
}
```

## 农历服务 API

### LunarService

农历相关业务逻辑服务。

```typescript
class LunarService {
  // 获取农历日期信息
  static getLunarDate(date: Date): LunarDateInfo
  
  // 获取指定年份的农历生日对应公历日期
  static getLunarBirthdayInYear(lunarBirthday: LunarDate, year: number): Date[]
  
  // 检查是否为农历节日
  static isLunarFestival(date: LunarDate): boolean
  
  // 获取农历节日信息
  static getLunarFestival(date: LunarDate): FestivalInfo | null
  
  // 获取生肖
  static getZodiac(year: number): string
  
  // 获取天干地支
  static getGanZhi(year: number): string
}
```

### LunarCalendar

农历转换核心算法类。

```typescript
class LunarCalendar {
  // 公历转农历
  static solarToLunar(year: number, month: number, day: number): LunarDate
  
  // 农历转公历
  static lunarToSolar(year: number, month: number, day: number, isLeap?: boolean): Date
  
  // 获取农历月份天数
  static getLunarMonthDays(year: number, month: number): number
  
  // 检查是否为闰月
  static isLeapMonth(year: number, month: number): boolean
  
  // 获取闰月
  static getLeapMonth(year: number): number
  
  // 获取农历年份天数
  static getLunarYearDays(year: number): number
}
```

## 祝福语服务 API

### GreetingService

祝福语生成和管理服务。

```typescript
class GreetingService {
  // 生成模板祝福语
  static generateTemplateGreeting(params: GreetingParams): string
  
  // 生成AI祝福语
  static async generateAIGreeting(params: AIGreetingParams): Promise<string>
  
  // 获取祝福语模板
  static getGreetingTemplates(occasion: GreetingOccasion): GreetingTemplate[]
  
  // 保存祝福语历史
  static async saveGreetingHistory(history: GreetingHistory): Promise<void>
  
  // 获取祝福语历史
  static async getGreetingHistory(contactId?: string): Promise<GreetingHistory[]>
  
  // 发送祝福语
  static async sendGreeting(params: SendGreetingParams): Promise<boolean>
  
  // 获取祝福语统计
  static async getGreetingStatistics(): Promise<GreetingStats>
}
```

#### 使用示例

```typescript
// 生成模板祝福语
const greeting = GreetingService.generateTemplateGreeting({
  contactName: '小明',
  age: 25,
  relation: RelationType.FRIEND,
  occasion: GreetingOccasion.BIRTHDAY,
  style: GreetingStyle.WARM
});

// 生成AI祝福语
const aiGreeting = await GreetingService.generateAIGreeting({
  contactName: '小红',
  relation: RelationType.FAMILY,
  age: 30,
  gender: Gender.FEMALE,
  occasion: GreetingOccasion.BIRTHDAY,
  style: GreetingStyle.CREATIVE,
  customInfo: '喜欢旅游和摄影'
});
```

## 设置服务 API

### SettingsService

应用设置管理服务。

```typescript
class SettingsService {
  // 获取设置
  static async getSetting<T>(key: string): Promise<T | null>
  
  // 保存设置
  static async setSetting<T>(key: string, value: T): Promise<void>
  
  // 获取所有设置
  static async getAllSettings(): Promise<AppSettings>
  
  // 重置设置
  static async resetSettings(): Promise<void>
  
  // 导出设置
  static async exportSettings(): Promise<SettingsExportData>
  
  // 导入设置
  static async importSettings(data: SettingsExportData): Promise<void>
  
  // 设置主题
  static async setTheme(theme: ThemeMode): Promise<void>
  
  // 设置通知偏好
  static async setNotificationPreferences(prefs: NotificationPreferences): Promise<void>
}
```

## 工具类 API

### DateUtils

日期处理工具类。

```typescript
class DateUtils {
  // 格式化日期
  static formatDate(date: Date, format: string): string
  
  // 解析日期字符串
  static parseDate(dateString: string): Date
  
  // 计算年龄
  static calculateAge(birthday: Date, referenceDate?: Date): number
  
  // 计算距离生日天数
  static daysToBirthday(birthday: Date, referenceDate?: Date): number
  
  // 获取生日在指定年份的日期
  static getBirthdayInYear(birthday: Date, year: number): Date
  
  // 检查是否为今天
  static isToday(date: Date): boolean
  
  // 获取周几
  static getWeekday(date: Date): string
  
  // 获取月份天数
  static getDaysInMonth(year: number, month: number): number
}
```

### LunarUtils

农历工具类。

```typescript
class LunarUtils {
  // 获取农历月份中文名
  static getLunarMonthName(month: number, isLeap: boolean = false): string
  
  // 获取农历日期中文名
  static getLunarDayName(day: number): string
  
  // 获取天干
  static getTianGan(index: number): string
  
  // 获取地支
  static getDiZhi(index: number): string
  
  // 获取生肖
  static getZodiacName(year: number): string
  
  // 获取二十四节气
  static getSolarTerm(year: number, month: number, day: number): string | null
}
```

### ValidationUtils

数据验证工具类。

```typescript
class ValidationUtils {
  // 验证邮箱格式
  static isValidEmail(email: string): boolean
  
  // 验证手机号格式
  static isValidPhone(phone: string): boolean
  
  // 验证日期格式
  static isValidDate(dateString: string): boolean
  
  // 验证姓名格式
  static isValidName(name: string): boolean
  
  // 验证年龄范围
  static isValidAge(age: number): boolean
  
  // 验证必填字段
  static isRequired(value: any): boolean
  
  // 验证字符串长度
  static isValidLength(text: string, minLength: number, maxLength: number): boolean
}
```

## 数据类型定义

### 基础类型

```typescript
// 联系人类型
interface Contact {
  id: string;
  name: string;
  relation: RelationType;
  birthday: BirthdayInfo;
  gender?: Gender;
  email?: string;
  phone?: string;
  avatar?: string;
  tags: string[];
  notes?: string;
  intimacyLevel: number;
  createdAt: Date;
  updatedAt: Date;
}

// 生日信息类型
interface BirthdayInfo {
  date: string; // YYYY-MM-DD 格式
  isLunar: boolean;
  lunarDate?: LunarDate;
}

// 农历日期类型
interface LunarDate {
  year: number;
  month: number;
  day: number;
  isLeap: boolean;
  yearGanZhi: string;
  monthGanZhi: string;
  dayGanZhi: string;
  zodiac: string;
  festival?: string;
}

// 祝福语参数类型
interface GreetingParams {
  contactName: string;
  age: number;
  relation: RelationType;
  occasion: GreetingOccasion;
  style: GreetingStyle;
  customTemplate?: string;
}

// AI祝福语参数类型
interface AIGreetingParams extends GreetingParams {
  gender?: Gender;
  customInfo?: string;
  previousGreetings?: string[];
}

// 应用设置类型
interface AppSettings {
  theme: ThemeMode;
  notifications: NotificationPreferences;
  privacy: PrivacySettings;
  ai: AISettings;
  backup: BackupSettings;
}
```

### 枚举类型

```typescript
// 关系类型
enum RelationType {
  FAMILY = 'family',
  FRIEND = 'friend',
  COLLEAGUE = 'colleague',
  OTHER = 'other'
}

// 性别类型
enum Gender {
  MALE = 'male',
  FEMALE = 'female'
}

// 祝福语场合
enum GreetingOccasion {
  BIRTHDAY = 'birthday',
  FESTIVAL = 'festival',
  ANNIVERSARY = 'anniversary',
  CUSTOM = 'custom'
}

// 祝福语风格
enum GreetingStyle {
  WARM = 'warm',
  HUMOROUS = 'humorous',
  FORMAL = 'formal',
  CREATIVE = 'creative'
}

// 主题模式
enum ThemeMode {
  LIGHT = 'light',
  DARK = 'dark',
  SYSTEM = 'system'
}

// 通知方式
enum NotificationMethod {
  PUSH = 'push',
  SMS = 'sms',
  EMAIL = 'email'
}
```

## 错误处理

### 错误类型

```typescript
// 基础错误类
class AppError extends Error {
  code: string;
  details?: any;
  
  constructor(message: string, code: string, details?: any) {
    super(message);
    this.code = code;
    this.details = details;
  }
}

// 数据库错误
class DatabaseError extends AppError {
  constructor(message: string, details?: any) {
    super(message, 'DATABASE_ERROR', details);
  }
}

// 验证错误
class ValidationError extends AppError {
  constructor(message: string, field?: string) {
    super(message, 'VALIDATION_ERROR', { field });
  }
}

// 网络错误
class NetworkError extends AppError {
  constructor(message: string, details?: any) {
    super(message, 'NETWORK_ERROR', details);
  }
}
```

### 错误码说明

| 错误码 | 描述 | 处理建议 |
|--------|------|----------|
| CONTACT_NOT_FOUND | 联系人不存在 | 检查联系人ID是否正确 |
| INVALID_DATE | 日期格式错误 | 使用YYYY-MM-DD格式 |
| DATABASE_CONNECTION_FAILED | 数据库连接失败 | 重试或重新初始化数据库 |
| AI_SERVICE_UNAVAILABLE | AI服务不可用 | 检查网络连接和API配置 |
| VALIDATION_FAILED | 数据验证失败 | 检查输入数据格式 |
| PERMISSION_DENIED | 权限不足 | 检查应用权限设置 |

## 最佳实践

### 1. 错误处理

```typescript
try {
  const contact = await ContactService.getContactById(id);
  if (!contact) {
    throw new AppError('联系人不存在', 'CONTACT_NOT_FOUND');
  }
  return contact;
} catch (error) {
  if (error instanceof AppError) {
    console.error(`应用错误: ${error.message}`, error.details);
  } else {
    console.error('未知错误:', error);
  }
  throw error;
}
```

### 2. 数据验证

```typescript
// 创建联系人前进行验证
function validateContactData(contact: ContactCreate): void {
  if (!ValidationUtils.isRequired(contact.name)) {
    throw new ValidationError('姓名不能为空', 'name');
  }
  
  if (contact.email && !ValidationUtils.isValidEmail(contact.email)) {
    throw new ValidationError('邮箱格式不正确', 'email');
  }
  
  if (contact.phone && !ValidationUtils.isValidPhone(contact.phone)) {
    throw new ValidationError('手机号格式不正确', 'phone');
  }
}
```

### 3. 异步操作

```typescript
// 使用 Promise.all 并行处理
async function loadDashboardData(): Promise<DashboardData> {
  const [todayBirthdays, upcomingBirthdays, totalContacts] = await Promise.all([
    ContactService.getTodayBirthdayContacts(),
    ContactService.getUpcomingBirthdayContacts(7),
    ContactService.getAllContacts()
  ]);
  
  return {
    todayBirthdays,
    upcomingBirthdays,
    totalContacts: totalContacts.length
  };
}
```

### 4. 缓存使用

```typescript
// 使用缓存提高性能
class GreetingTemplateCache {
  private static cache = new Map<string, GreetingTemplate[]>();
  
  static getTemplates(occasion: GreetingOccasion): GreetingTemplate[] {
    const key = occasion.toString();
    if (!this.cache.has(key)) {
      const templates = GreetingService.loadTemplates(occasion);
      this.cache.set(key, templates);
    }
    return this.cache.get(key)!;
  }
  
  static clearCache(): void {
    this.cache.clear();
  }
}
```

## 版本信息

- **API版本**: 1.0.0
- **兼容性**: HarmonyOS 5.0.5(17)+
- **更新日期**: 2025-09-06

---

*本文档持续更新，如有问题请提交Issue或PR*