/**
 * 联系人相关类型定义
 * 定义联系人管理功能中使用的类型和接口
 */

import { RelationType, Gender } from './CommonTypes';

// 年龄分布接口
export interface AgeDistribution {
  under18: number;
  age18to30: number;
  age31to50: number;
  over50: number;
}

// 即将到来的生日统计接口
export interface UpcomingBirthdayStats {
  today: number;
  thisWeek: number;
  thisMonth: number;
  nextMonth: number;
}

// 排序配置接口
export interface SortConfig {
  field: ContactSortField;
  order: 'asc' | 'desc';
}

// 导入错误接口
export interface ImportError {
  row: number;
  data: ContactImportData;
  error: string;
}

// 导入警告接口
export interface ImportWarning {
  row: number;
  data: ContactImportData;
  warning: string;
}

// 验证规则接口
export interface NameValidationRule {
  required: boolean;
  minLength: number;
  maxLength: number;
  pattern?: RegExp;
}

export interface PhoneValidationRule {
  pattern: RegExp;
  required: boolean;
}

export interface EmailValidationRule {
  pattern: RegExp;
  required: boolean;
}

export interface BirthdayValidationRule {
  required: boolean;
  minDate?: string;
  maxDate?: string;
}

export interface IntimacyLevelValidationRule {
  min: number;
  max: number;
  default: number;
}

export interface TagsValidationRule {
  maxCount: number;
  maxLength: number;
}

// 最近祝福接口
export interface RecentGreeting {
  id: string;
  type: string;
  content: string;
  createdAt: string;
}

// 即将到来的事件接口
export interface UpcomingEvent {
  type: 'birthday' | 'anniversary';
  date: string;
  daysUntil: number;
}

// 联系人统计详情接口
export interface ContactStatisticsDetail {
  totalGreetings: number;
  lastContact: string;
  contactFrequency: number;
}

// 联系人基础信息接口
export interface ContactInfo {
  id: string;
  name: string;
  avatar?: string;
  phone?: string;
  email?: string;
  relation: RelationType;
  gender: Gender;
  tags: string[];
  notes?: string;
  createdAt: string;
  updatedAt: string;
}

// 生日信息接口
export interface BirthdayInfo {
  date: string;           // YYYY-MM-DD格式或MM-DD格式（公历不知道年份时）
  isLunar: boolean;       // 是否农历生日
  lunarDate?: string;     // 农历日期字符串
  year?: number;          // 出生年份（可选）
  month: number;          // 出生月份
  day: number;            // 出生日期
  age?: number;           // 年龄
  nextBirthday?: string;  // 下次生日日期
  daysUntilBirthday?: number; // 距离下次生日天数
}

// 自定义属性接口
export interface CustomAttribute {
  id: string;             // 属性ID
  name: string;           // 属性名称
  value: string;          // 属性值
  category: string;       // 属性分类
  icon?: string;          // 图标
  color?: string;         // 颜色
}

// 扩展联系人信息接口
export interface ExtendedContactInfo {
  interests?: string[];       // 兴趣爱好
  dislikes?: string[];        // 讨厌的事
  favoriteFoods?: string[];   // 想吃的美食
  taboos?: string[];          // 禁忌的事
  occupation?: string;        // 职业
  company?: string;           // 公司
  department?: string;        // 部门
  position?: string;          // 职位
  address?: string;           // 地址
  socialMedia?: Map<string, string>; // 社交媒体账号
  customAttributes?: CustomAttribute[]; // 自定义属性
}

// 联系人完整信息接口
export interface Contact extends ContactInfo, ExtendedContactInfo {
  birthday: BirthdayInfo;
  intimacyLevel: number;  // 亲密度等级 1-5
  isFavorite: boolean;    // 是否收藏
  lastContactDate?: string; // 最后联系日期
}

// 联系人创建参数接口
export interface CreateContactParams extends Partial<ExtendedContactInfo> {
  name: string;
  relation: RelationType;
  birthday: BirthdayInfo;
  gender?: Gender;
  phone?: string;
  email?: string;
  avatar?: string;
  tags?: string[];
  notes?: string;
  intimacyLevel?: number;
}

// 联系人更新参数接口
export interface UpdateContactParams {
  name?: string;
  phone?: string;
  email?: string;
  birthday?: BirthdayInfo;
  relation?: RelationType;
  gender?: Gender;
  avatar?: string;
  tags?: string[];
  notes?: string;
  isFavorite?: boolean;
  intimacyLevel?: number;
}

// 联系人搜索参数接口
export interface ContactSearchParams {
  keyword?: string;
  relation?: RelationType;
  gender?: Gender;
  tags?: string[];
  isLunar?: boolean;
  hasUpcomingBirthday?: boolean;
  intimacyLevel?: number;
  isFavorite?: boolean;
  sortBy?: ContactSortField;
  sortOrder?: 'asc' | 'desc';
  page?: number;
  pageSize?: number;
}

// 联系人排序字段枚举
export enum ContactSortField {
  NAME = 'name',
  BIRTHDAY = 'birthday',
  CREATED_AT = 'createdAt',
  UPDATED_AT = 'updatedAt',
  INTIMACY_LEVEL = 'intimacyLevel',
  DAYS_UNTIL_BIRTHDAY = 'daysUntilBirthday'
}

// 关系统计接口
export interface RelationStats {
  family: number;
  friend: number;
  colleague: number;
  other: number;
}

// 性别统计接口  
export interface GenderStats {
  male: number;
  female: number;
  unknown: number;
}

// 联系人统计信息接口
export interface ContactStatistics {
  total: number;
  byRelation: RelationStats;
  byGender: GenderStats;
  byAge: AgeDistribution;
  upcomingBirthdays: UpcomingBirthdayStats;
  averageIntimacyLevel: number;
  favoriteCount: number;
}

// 联系人分组配置接口
export interface ContactGroupConfig {
  id: string;
  name: string;
  color: string;
  icon?: string;
  filter: ContactSearchParams;
  sortConfig?: SortConfig;
}

// 联系人导入数据接口
export interface ContactImportData {
  name: string;
  relation?: string;
  birthday?: string;
  birthdayYear?: number | string;    // 出生年份
  birthdayMonth?: number | string;   // 出生月份
  birthdayDay?: number | string;     // 出生日期
  isLunar?: boolean | string;
  age?: number | string;             // 年龄（用于农历生日）
  gender?: string;
  phone?: string;
  email?: string;
  tags?: string | string[];
  notes?: string;
  intimacyLevel?: number | string;
  // 扩展属性
  interests?: string | string[];
  dislikes?: string | string[];
  favoriteFoods?: string | string[];
  taboos?: string | string[];
  occupation?: string;
  company?: string;
  department?: string;
  position?: string;
  address?: string;
  socialMedia?: string | Record<string, string>;
  customAttributes?: string | CustomAttribute[];
}

// 联系人导入结果接口
export interface ContactImportResult {
  total: number;
  successful: number;
  failed: number;
  errors: ImportError[];
  warnings: ImportWarning[];
}

// 联系人验证规则接口
export interface ContactValidationRules {
  name: NameValidationRule;
  phone: PhoneValidationRule;
  email: EmailValidationRule;
  birthday: BirthdayValidationRule;
  intimacyLevel: IntimacyLevelValidationRule;
  tags: TagsValidationRule;
}

// 联系人操作类型枚举
export enum ContactOperationType {
  CREATE = 'create',
  UPDATE = 'update',
  DELETE = 'delete',
  BATCH_DELETE = 'batch_delete',
  IMPORT = 'import',
  EXPORT = 'export'
}

// 联系人操作记录接口
export interface ContactOperationRecord {
  id: string;
  type: ContactOperationType;
  contactId?: string;
  contactIds?: string[];
  oldData?: Contact;
  newData?: Contact;
  timestamp: string;
  operator?: string;
  description?: string;
}

// 联系人列表视图配置接口
export interface ContactListViewConfig {
  showAvatar: boolean;
  showPhone: boolean;
  showEmail: boolean;
  showBirthday: boolean;
  showAge: boolean;
  showTags: boolean;
  showIntimacyLevel: boolean;
  showRelation: boolean;
  cardLayout: 'compact' | 'normal' | 'detailed';
  sortField: ContactSortField;
  sortOrder: 'asc' | 'desc';
  itemsPerPage: number;
}

// 快速操作配置接口
export interface QuickActionConfig {
  id: string;
  name: string;
  icon: string;
  color: string;
  action: (contact: Contact) => void;
  visible: (contact: Contact) => boolean;
}

// 联系人详情页面数据接口
export interface ContactDetailData {
  contact: Contact;
  recentGreetings: RecentGreeting[];
  upcomingEvents: UpcomingEvent[];
  statistics: ContactStatisticsDetail;
}

// 纪念日类型枚举
export enum AnniversaryType {
  MARRIAGE = 'marriage',           // 结婚纪念日
  LOVE = 'love',                  // 恋爱纪念日  
  FRIENDSHIP = 'friendship',       // 友谊纪念日
  WORK = 'work',                  // 工作纪念日
  CUSTOM = 'custom'               // 自定义纪念日
}

// 纪念日基础信息接口
export interface Anniversary {
  id: string;
  name: string;                   // 纪念日名称
  description?: string;           // 描述
  date: string;                   // 纪念日期 YYYY-MM-DD
  type: AnniversaryType;          // 纪念日类型
  isLunar: boolean;               // 是否农历
  lunarDate?: string;             // 农历日期
  relatedContacts?: string[];     // 相关联系人ID
  reminderDays?: number;          // 提前提醒天数
  isActive: boolean;              // 是否启用
  createdAt: string;
  updatedAt: string;
}

// 今日纪念日接口
export interface TodayAnniversary extends Anniversary {
  yearsCount: number;             // 周年数
  nextAnniversary?: string;       // 下次纪念日期
  daysUntilNext?: number;         // 距离下次天数
}



