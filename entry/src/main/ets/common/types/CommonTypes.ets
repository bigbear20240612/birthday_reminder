/**
 * 通用类型定义
 * 定义应用中使用的通用类型、枚举和接口
 */

// API响应基础接口
export interface ApiResponse<T = Record<string, string | number | boolean>> {
  code: number;
  message: string;
  data?: T;
  timestamp: number;
  success: boolean;
}

// 通用分页接口
export interface PaginationParams {
  page: number;
  pageSize: number;
  total?: number;
}

// 分页信息接口
export interface PaginationInfo {
  current: number;
  pageSize: number;
  total: number;
  totalPages: number;
}

// 分页响应接口
export interface PaginatedResponse<T> {
  items: T[];
  pagination: PaginationInfo;
}

// 应用主题枚举
export enum ThemeMode {
  LIGHT = 'light',
  DARK = 'dark',
  AUTO = 'auto',
  SYSTEM = 'system'
}

// 语言枚举
export enum Language {
  ZH_CN = 'zh_CN',
  EN_US = 'en_US'
}

// 性别枚举
export enum Gender {
  MALE = 'male',
  FEMALE = 'female',
  UNKNOWN = 'unknown'
}

// 关系类型枚举
export enum RelationType {
  FAMILY = 'family',      // 家人
  FRIEND = 'friend',      // 朋友
  COLLEAGUE = 'colleague', // 同事
  OTHER = 'other'         // 其他
}

// 祝福语风格枚举
export enum GreetingStyle {
  WARM = 'warm',         // 温馨
  FORMAL = 'formal',     // 正式
  HUMOROUS = 'humorous', // 幽默
  POETIC = 'poetic',     // 诗意
  SIMPLE = 'simple'      // 简洁
}

// 祝福语场合枚举
export enum GreetingOccasion {
  BIRTHDAY = 'birthday',           // 生日
  ANNIVERSARY = 'anniversary',     // 纪念日
  HOLIDAY = 'holiday',             // 节日
  NEW_YEAR = 'new_year',          // 新年
  SPRING_FESTIVAL = 'spring_festival', // 春节
  VALENTINE = 'valentine',         // 情人节
  MOTHER_DAY = 'mother_day',       // 母亲节
  FATHER_DAY = 'father_day',       // 父亲节
  CHRISTMAS = 'christmas',         // 圣诞节
  GRADUATION = 'graduation',       // 毕业
  WEDDING = 'wedding',             // 婚礼
  OTHER = 'other',                 // 其他
  CUSTOM = 'custom'                // 自定义
}

// 祝福语语言枚举
export enum GreetingLanguage {
  ZH_CN = 'zh_CN',  // 中文
  EN_US = 'en_US'   // 英文
}

// 提醒类型枚举
export enum ReminderType {
  BIRTHDAY = 'birthday',        // 生日提醒
  ANNIVERSARY = 'anniversary'   // 纪念日提醒
}

// 通知状态枚举
export enum NotificationStatus {
  PENDING = 'pending',     // 待发送
  SENT = 'sent',          // 已发送
  FAILED = 'failed'       // 发送失败
}

// 数据导入导出格式枚举
export enum DataFormat {
  JSON = 'json',
  CSV = 'csv',
  EXCEL = 'excel'
}

// 错误代码枚举
export enum ErrorCode {
  SUCCESS = 0,
  UNKNOWN_ERROR = 1000,
  NETWORK_ERROR = 1001,
  PERMISSION_DENIED = 1002,
  DATA_NOT_FOUND = 1003,
  INVALID_PARAMETER = 1004,
  DATABASE_ERROR = 1005,
  STORAGE_ERROR = 1006,
  VALIDATION_ERROR = 1007
}

// 应用错误接口
export interface AppError {
  code: ErrorCode;
  message: string;
  details?: Record<string, string | number | boolean>;
  timestamp: number;
}

// 验证结果接口
export interface ValidationResult {
  isValid: boolean;
  errors: string[];
  warnings?: string[];
}

// 选择器选项接口
export interface SelectOption {
  label: string;
  value: string | number;
  disabled?: boolean;
  icon?: string;
}

// 统计数据接口
export interface Statistics {
  totalContacts: number;
  todayBirthdays: number;
  weekBirthdays: number;
  monthBirthdays: number;
  upcomingBirthdays: number;
  totalAnniversaries: number;
}

// 搜索参数接口
export interface SearchParams {
  keyword?: string;
  relationType?: RelationType;
  gender?: Gender;
  tags?: string[];
  isLunar?: boolean;
  sortBy?: string;
  sortOrder?: 'asc' | 'desc';
}

// 排序配置接口
export interface SortConfig {
  field: string;
  order: 'asc' | 'desc';
  label: string;
}

// 文件信息接口
export interface FileInfo {
  name: string;
  size: number;
  type: string;
  lastModified: number;
  path?: string;
}

// 版本信息接口
export interface VersionInfo {
  version: string;
  buildNumber: string;
  releaseDate: string;
  features: string[];
  bugFixes: string[];
}

// 位置信息接口
export interface Position {
  x: number;
  y: number;
}

// 尺寸信息接口
export interface Size {
  width: number;
  height: number;
}

// 矩形区域接口
export interface Rectangle extends Position, Size {}

// 文本颜色接口
export interface TextColorConfig {
  primary: string;
  secondary: string;
  disabled: string;
}

// 颜色配置接口
export interface ColorConfig {
  primary: string;
  secondary: string;
  accent: string;
  background: string;
  surface: string;
  error: string;
  warning: string;
  success: string;
  info: string;
  text: TextColorConfig;
}

// 动画配置接口
export interface AnimationConfig {
  duration: number;
  easing: string;
  delay?: number;
}

// 触觉反馈类型枚举
export enum HapticFeedbackType {
  LIGHT = 'light',
  MEDIUM = 'medium',
  HEAVY = 'heavy',
  SUCCESS = 'success',
  WARNING = 'warning',
  ERROR = 'error'
}

// 回调函数类型
export type Callback<T = void> = (result: T) => void;
export type AsyncCallback<T = void> = (result: T) => Promise<void>;
export type EventHandler<T = Record<string, string | number | boolean>> = (event: T) => void;

// 条件判断函数类型
export type Predicate<T> = (item: T) => boolean;

// 映射函数类型
export type Mapper<T, R> = (item: T) => R;

// 比较函数类型
export type Comparator<T> = (a: T, b: T) => number;

// 通知方式枚举
export enum NotificationMethod {
  PUSH = 'push',
  SMS = 'sms',
  EMAIL = 'email',
  WECHAT = 'wechat'
}

// 提醒频率枚举
export enum ReminderFrequency {
  ONCE = 'once',
  DAILY = 'daily',
  WEEKLY = 'weekly',
  MONTHLY = 'monthly'
}

// 安全级别枚举
export enum SecurityLevel {
  LOW = 'low',
  MEDIUM = 'medium',
  HIGH = 'high'
}

// 备份配置接口
export interface BackupConfig {
  enabled: boolean;
  frequency: BackupFrequency;
  location: BackupLocation;
  maxBackups: number;
  includeImages: boolean;
}

// 备份频率枚举
export enum BackupFrequency {
  DAILY = 'daily',
  WEEKLY = 'weekly',
  MONTHLY = 'monthly',
  MANUAL = 'manual'
}

// 备份位置枚举
export enum BackupLocation {
  LOCAL = 'local',
  ICLOUD = 'icloud',
  GOOGLE_DRIVE = 'google_drive',
  CUSTOM = 'custom'
}

// 通用阴影接口
export interface CommonShadow {
  radius: number;
  color: string;
  offsetX: number;
  offsetY: number;
}

// 导航菜单项接口
export interface NavigationMenuItem {
  value: string;
  icon: string;
  action: () => void;
}