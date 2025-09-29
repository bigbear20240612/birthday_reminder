/**
 * 设置相关类型定义
 * 定义应用设置和配置功能中使用的类型和接口
 */

import { ThemeMode, Language, NotificationStatus, NotificationMethod, ReminderFrequency, SecurityLevel } from './CommonTypes';
import { AIGreetingConfig, AIProvider } from './GreetingTypes';

// 应用设置接口 (兼容SettingsService)
export interface AppSettings {
  version: string;
  language: LanguageSettings;
  theme: ThemeSettings;
  notification: NotificationSettings;
  reminder: ReminderSettings;
  privacy: PrivacySettings;
  ai: AISettings;
  data: DataSettings;
  security: SecuritySettings;
  accessibility: AccessibilitySettings;
  createdAt: string;
  updatedAt: string;
}

// 主题配置接口
export interface ThemeConfig {
  mode: ThemeMode;
  primaryColor: string;
  accentColor: string;
  customColors?: Record<string, string>;
  animationEnabled: boolean;
  animationDuration: number;
  fontSize: FontSize;
  borderRadius: BorderRadius;
}

// 主题设置接口（为ThemeSettings别名）
export interface ThemeSettings extends ThemeConfig {
  // 继承ThemeConfig的所有属性
}

// 通知设置接口（为NotificationSettings别名）
export interface NotificationSettings extends NotificationConfig {
  // 继承NotificationConfig的所有属性
}

// 基础提醒设置接口
export interface BaseReminderSettings {
  enabled: boolean;
  advanceDays: number[];
  frequency: string;
  customTime: string;
  weekendReminder: boolean;
  lunarBirthdayReminder: boolean;
}

// 生日提醒配置接口
export interface BirthdayReminderConfig {
  enabled: boolean;
  advanceDays: number[];
  reminderTime: string; // HH:MM
  lunarBirthdayEnabled: boolean;
}

// 纪念日提醒配置接口
export interface AnniversaryReminderConfig {
  enabled: boolean;
  advanceDays: number[];
  reminderTime: string;
}

// 重复提醒配置接口
export interface RepeatReminderConfig {
  enabled: boolean;
  interval: number; // 分钟
  maxRepeats: number;
}

// 自动备份配置接口
export interface AutoBackupConfig {
  enabled: boolean;
  frequency: BackupFrequency;
  location: BackupLocation;
  maxBackups: number;
  includeImages: boolean;
}

// 数据保留配置接口
export interface DataRetentionConfig {
  keepDeletedContacts: number; // 天数
  keepGreetingHistory: number; // 天数
  keepOperationLogs: number;   // 天数
}

// 同步配置接口
export interface SyncConfig {
  enabled: boolean;
  provider: SyncProvider;
  lastSyncTime?: string;
  autoSync: boolean;
  syncInterval: number; // 小时
}

// 开发者配置接口
export interface DeveloperConfig {
  debugMode: boolean;
  enableLogging: boolean;
  logLevel: LogLevel;
  showPerformanceMetrics: boolean;
}

// 实验性配置接口
export interface ExperimentalConfig {
  betaFeatures: boolean;
  featureFlags: Record<string, boolean>;
}

// 网络配置接口
export interface NetworkConfig {
  timeout: number;
  retryAttempts: number;
  useProxy: boolean;
  proxyConfig?: ProxyConfig;
}

// 性能配置接口
export interface PerformanceConfig {
  enableCache: boolean;
  cacheSize: number; // MB
  lazyLoading: boolean;
  animationOptimization: boolean;
}

// 时间范围接口
export interface TimeRange {
  min: string;
  max: string;
}

// 提醒时间验证规则接口
export interface ReminderTimeValidationRule {
  format: RegExp;
  range: TimeRange;
}

// 提前天数验证规则接口
export interface AdvanceDaysValidationRule {
  min: number;
  max: number;
  allowedValues: number[];
}

// 动画时长验证规则接口
export interface AnimationDurationValidationRule {
  min: number;
  max: number;
}

// 自动锁定超时验证规则接口
export interface AutoLockTimeoutValidationRule {
  allowedValues: number[];
}

// 设置冲突接口
export interface SettingsConflict {
  key: string;
  localValue: string | number | boolean | Record<string, string | number | boolean>;
  remoteValue: string | number | boolean | Record<string, string | number | boolean>;
}

// 隐私设置接口（为PrivacySettings别名）
export interface PrivacySettings extends PrivacyConfig {
  // 继承PrivacyConfig的所有属性
}

// AI设置接口（为AISettings别名）
export interface AISettings extends AIGreetingConfig {
  // 继承AIGreetingConfig的所有属性
}

// 数据设置接口（为DataSettings别名）
export interface DataSettings extends DataConfig {
  // 继承DataConfig的所有属性
}

// 安全设置接口
export interface SecuritySettings {
  level: string;
  biometricAuth: boolean;
  appLock: boolean;
  dataEncryption: boolean;
  sessionTimeout: number;
}

// 无障碍设置接口
export interface AccessibilitySettings {
  highContrast: boolean;
  largeText: boolean;
  screenReader: boolean;
  reducedMotion: boolean;
  colorBlindSupport: boolean;
}

// 语言设置接口
export interface LanguageSettings {
  locale: Language;
  dateFormat: string;
  timeFormat: string;
  firstDayOfWeek: string;
}

// 更新应用设置参数接口
export interface UpdateAppSettingsParams {
  theme?: Partial<ThemeSettings>;
  notification?: Partial<NotificationSettings>;
  reminder?: Partial<ReminderSettings>;
  privacy?: Partial<PrivacySettings>;
  ai?: Partial<AISettings>;
  data?: Partial<DataSettings>;
  security?: Partial<SecuritySettings>;
  accessibility?: Partial<AccessibilitySettings>;
  language?: Partial<LanguageSettings>;
}

// 设置导出内容接口
export interface SettingsExportContent {
  theme: ThemeSettings;
  notification: NotificationSettings;
  reminder: ReminderSettings;
  privacy: PrivacySettings;
  ai: AISettings;
  data: DataSettings;
  accessibility: AccessibilitySettings;
  language: LanguageSettings;
}

// 设置导出数据接口
export interface SettingsExportData {
  version: string;
  exportedAt: string;
  settings: SettingsExportContent;
}

// 字体大小枚举
export enum FontSize {
  SMALL = 'small',
  MEDIUM = 'medium',
  LARGE = 'large',
  EXTRA_LARGE = 'extra_large'
}

// 圆角大小枚举
export enum BorderRadius {
  NONE = 'none',
  SMALL = 'small',
  MEDIUM = 'medium',
  LARGE = 'large',
  EXTRA_LARGE = 'extra_large'
}

// 安静时间配置接口
export interface QuietHoursConfig {
  enabled: boolean;
  startTime: string; // HH:MM
  endTime: string;   // HH:MM
}

// 通知声音配置接口
export interface NotificationSoundConfig {
  enabled: boolean;
  soundUri?: string;
  volume: number;
}

// 通知震动配置接口
export interface NotificationVibrationConfig {
  enabled: boolean;
  pattern?: number[];
}

// 通知配置接口
export interface NotificationConfig {
  enabled: boolean;
  channels: Record<NotificationChannel, NotificationChannelConfig>;
  quietHours: QuietHoursConfig;
  sound: NotificationSoundConfig;
  vibration: NotificationVibrationConfig;
  reminderSettings: ReminderSettings;
}

// 通知渠道枚举
export enum NotificationChannel {
  BIRTHDAY_REMINDER = 'birthday_reminder',
  ANNIVERSARY_REMINDER = 'anniversary_reminder',
  GREETING_NOTIFICATION = 'greeting_notification',
  SYSTEM_UPDATE = 'system_update'
}

// 通知渠道配置接口
export interface NotificationChannelConfig {
  enabled: boolean;
  importance: NotificationImportance;
  showBadge: boolean;
  sound: boolean;
  vibration: boolean;
  lightColor?: string;
}

// 通知重要性枚举
export enum NotificationImportance {
  LOW = 'low',
  DEFAULT = 'default',
  HIGH = 'high',
  MAX = 'max'
}

// 提醒设置接口
export interface ReminderSettings {
  birthdayReminder: BirthdayReminderConfig;
  anniversaryReminder: AnniversaryReminderConfig;
  repeatReminder: RepeatReminderConfig;
}

// 显示配置接口
export interface DisplayConfig {
  showLunarCalendar: boolean;
  showAge: boolean;
  showZodiac: boolean;
  showCountdown: boolean;
  calendarView: CalendarViewType;
  contactListView: ContactListViewType;
  dateFormat: DateFormat;
  timeFormat: TimeFormat;
  weekStartsOn: WeekDay;
}

// 日历视图类型枚举
export enum CalendarViewType {
  MONTH = 'month',
  WEEK = 'week',
  AGENDA = 'agenda'
}

// 联系人列表视图类型枚举
export enum ContactListViewType {
  LIST = 'list',
  GRID = 'grid',
  CARD = 'card'
}

// 日期格式枚举
export enum DateFormat {
  YYYY_MM_DD = 'YYYY-MM-DD',
  MM_DD_YYYY = 'MM/DD/YYYY',
  DD_MM_YYYY = 'DD/MM/YYYY',
  YYYY_MM_DD_CN = 'YYYY年MM月DD日',
  MM_DD_CN = 'MM月DD日'
}

// 时间格式枚举
export enum TimeFormat {
  FORMAT_12H = '12h',
  FORMAT_24H = '24h'
}

// 星期枚举
export enum WeekDay {
  SUNDAY = 0,
  MONDAY = 1
}

// 隐私配置接口
export interface PrivacyConfig {
  dataEncryption: boolean;
  biometricLock: boolean;
  autoLockTimeout: number; // 分钟
  anonymousAnalytics: boolean;
  crashReporting: boolean;
  locationTracking: boolean;
  contactSyncEnabled: boolean;
  backupToCloud: boolean;
  shareUsageData: boolean;
}

// 数据配置接口
export interface DataConfig {
  autoBackup: AutoBackupConfig;
  dataRetention: DataRetentionConfig;
  syncConfig: SyncConfig;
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

// 同步提供商枚举
export enum SyncProvider {
  ICLOUD = 'icloud',
  GOOGLE = 'google',
  MICROSOFT = 'microsoft',
  CUSTOM = 'custom'
}

// 高级配置接口
export interface AdvancedConfig {
  developer: DeveloperConfig;
  experimental: ExperimentalConfig;
  network: NetworkConfig;
  performance: PerformanceConfig;
}

// 日志级别枚举
export enum LogLevel {
  DEBUG = 'debug',
  INFO = 'info',
  WARN = 'warn',
  ERROR = 'error'
}

// 代理配置接口
export interface ProxyConfig {
  host: string;
  port: number;
  username?: string;
  password?: string;
  type: 'http' | 'https' | 'socks5';
}

// 设置验证规则接口
export interface SettingsValidationRules {
  reminderTime: ReminderTimeValidationRule;
  advanceDays: AdvanceDaysValidationRule;
  animationDuration: AnimationDurationValidationRule;
  autoLockTimeout: AutoLockTimeoutValidationRule;
}

// 设置导入导出接口
export interface SettingsBackup {
  version: string;
  exportedAt: string;
  settings: AppSettings;
  checksum: string;
}

// 设置重置选项接口
export interface SettingsResetOptions {
  resetTheme: boolean;
  resetNotifications: boolean;
  resetDisplay: boolean;
  resetPrivacy: boolean;
  resetAI: boolean;
  resetData: boolean;
  resetAdvanced: boolean;
  keepUserData: boolean;
}

// 设置变更历史接口
export interface SettingsChangeHistory {
  id: string;
  settingKey: string;
  oldValue: string | number | boolean | Record<string, string | number | boolean>;
  newValue: string | number | boolean | Record<string, string | number | boolean>;
  changedAt: string;
  source: SettingsChangeSource;
}

// 设置变更源枚举
export enum SettingsChangeSource {
  USER = 'user',
  SYSTEM = 'system',
  IMPORT = 'import',
  MIGRATION = 'migration'
}

// 设置同步状态接口
export interface SettingsSyncStatus {
  lastSyncTime: string;
  status: 'success' | 'failed' | 'in_progress';
  conflicts: SettingsConflict[];
  errorMessage?: string;
}

// 设置迁移规则接口
export interface SettingsMigrationRule {
  key: string;
  transform: (oldValue: Record<string, string | number | boolean>) => Record<string, string | number | boolean>;
  fallback?: Record<string, string | number | boolean>;
}

// 设置迁移配置接口
export interface SettingsMigrationConfig {
  fromVersion: string;
  toVersion: string;
  migrations: SettingsMigrationRule[];
}

// 新增SettingsService需要的接口定义

// 通知设置接口
export interface NotificationSettings {
  enabled: boolean;
  methods: NotificationMethod[];
  sound: boolean;
  vibration: boolean;
  showPreview: boolean;
  quietHours: QuietHoursConfig;
}

// 安静时间配置接口
export interface QuietHoursConfig {
  enabled: boolean;
  startTime: string;
  endTime: string;
}

// 提醒设置接口
export interface ReminderSettings {
  enabled: boolean;
  advanceDays: number[];
  frequency: ReminderFrequency;
  customTime: string;
  weekendReminder: boolean;
  lunarBirthdayReminder: boolean;
}

// 隐私设置接口
export interface PrivacySettings {
  dataEncryption: boolean;
  biometricLock: boolean;
  autoLockTimeout: number;
  anonymousAnalytics: boolean;
  crashReporting: boolean;
  locationTracking: boolean;
  contactSyncEnabled: boolean;
  backupToCloud: boolean;
  shareUsageData: boolean;
  dataCollection: boolean;
  analytics: boolean;
  locationAccess: boolean;
  contactAccess: boolean;
}

// AI设置接口
export interface AISettings {
  enabled: boolean;
  provider: string;
  personalization: boolean;
  responseLength: string;
  creativity: number;
  language: Language;
  apiProvider: AIProvider;
  apiKey: string;
  apiUrl?: string;
  model: string;
  maxTokens: number;
  temperature: number;
  customPrompt?: string;
}

// 数据设置接口
export interface DataSettings {
  autoBackup: boolean;
  backupFrequency: BackupFrequency;
  backupLocation: BackupLocation;
  maxBackupFiles: number;
  syncEnabled: boolean;
  dataRetention: number;
  syncConfig: SyncConfig;
}

// 安全设置接口
export interface SecuritySettings {
  level: SecurityLevel;
  biometricAuth: boolean;
  appLock: boolean;
  dataEncryption: boolean;
  sessionTimeout: number;
}

// 无障碍设置接口
export interface AccessibilitySettings {
  highContrast: boolean;
  largeText: boolean;
  screenReader: boolean;
  reducedMotion: boolean;
  colorBlindSupport: boolean;
}

// 语言设置接口
export interface LanguageSettings {
  current: Language;
  fallback: Language;
  autoDetect: boolean;
}

// 更新设置参数接口
export interface UpdateAppSettingsParams {
  theme?: Partial<ThemeSettings>;
  notification?: Partial<NotificationSettings>;
  reminder?: Partial<ReminderSettings>;
  privacy?: Partial<PrivacySettings>;
  ai?: Partial<AISettings>;
  data?: Partial<DataSettings>;
  security?: Partial<SecuritySettings>;
  accessibility?: Partial<AccessibilitySettings>;
  language?: Partial<LanguageSettings>;
}

// 设置导出数据接口
export interface SettingsExportData {
  version: string;
  exportedAt: string;
  settings: SettingsExportContent;
}

// 设置导出内容接口
export interface SettingsExportContent {
  theme: ThemeSettings;
  notification: NotificationSettings;
  reminder: ReminderSettings;
  privacy: PrivacySettings;
  ai: AISettings;
  data: DataSettings;
  accessibility: AccessibilitySettings;
  language: LanguageSettings;
}

// 备份频率枚举
export enum BackupFrequency {
  DAILY = 'daily',
  WEEKLY = 'weekly',
  MONTHLY = 'monthly'
}

// 备份位置枚举
export enum BackupLocation {
  LOCAL = 'local',
  CLOUD = 'cloud',
  EXTERNAL = 'external'
}

// 同步配置接口
export interface SyncConfig {
  enabled: boolean;
  provider: SyncProvider;
  lastSyncTime?: string;
  autoSync: boolean;
  syncInterval: number;
}

// 同步提供商枚举
export enum SyncProvider {
  HUAWEI = 'huawei',
  CUSTOM = 'custom'
}

// 字体大小枚举
export enum FontSize {
  SMALL = 'small',
  MEDIUM = 'medium',
  LARGE = 'large',
  EXTRA_LARGE = 'extra_large'
}

// 边框半径枚举
export enum BorderRadius {
  NONE = 'none',
  SMALL = 'small',
  MEDIUM = 'medium',
  LARGE = 'large'
}