/**
 * 应用常量定义
 * 包含应用级别的常量配置
 */

export class AppConstants {
  // 应用基础信息
  static readonly APP_NAME: string = '生日提醒';
  static readonly APP_VERSION: string = '2.0.0';
  static readonly APP_BUILD: string = '20250913';

  // 存储配置
  static readonly STORAGE_NAME: string = 'birthday_reminder_storage';
  static readonly SECURE_STORAGE_NAME: string = 'birthday_reminder_secure';
  
  // 数据库配置
  static readonly DATABASE_NAME: string = 'birthday_reminder.db';
  static readonly DATABASE_VERSION: number = 1;

  // UI配置
  static readonly DEFAULT_ANIMATION_DURATION: number = 300;
  static readonly PAGE_TRANSITION_DURATION: number = 200;
  static readonly TOAST_DURATION: number = 2000;

  // 分页配置
  static readonly DEFAULT_PAGE_SIZE: number = 20;
  static readonly MAX_PAGE_SIZE: number = 100;

  // 网络配置
  static readonly REQUEST_TIMEOUT: number = 10000;
  static readonly RETRY_COUNT: number = 3;

  // 文件配置
  static readonly MAX_FILE_SIZE: number = 10 * 1024 * 1024; // 10MB
  static readonly SUPPORTED_IMAGE_TYPES: string[] = ['.jpg', '.jpeg', '.png', '.webp'];

  // 日期配置
  static readonly MIN_YEAR: number = 1900;
  static readonly MAX_YEAR: number = 2100;
  static readonly LUNAR_BASE_YEAR: number = 2020;
  static readonly LUNAR_MAX_YEAR: number = 2030;

  // 权限配置
  static readonly REQUIRED_PERMISSIONS: string[] = [
    'ohos.permission.INTERNET',
    'ohos.permission.WRITE_MEDIA',
    'ohos.permission.READ_MEDIA',
    'ohos.permission.CAMERA'
  ];

  // AI模型配置
  static readonly AI_API_TIMEOUT: number = 30000;
  static readonly AI_MAX_RETRY: number = 2;
  static readonly AI_DEFAULT_TEMPERATURE: number = 0.7;
}

/**
 * 路由常量
 */
export class RouteConstants {
  static readonly INDEX: string = 'pages/Index';
  static readonly CONTACT_DETAIL: string = 'pages/ContactDetailPage';
  static readonly CONTACT_EDIT: string = 'pages/ContactEditPage';
  static readonly CONTACT_IMPORT: string = 'pages/ContactImportPage';
  static readonly GREETING_SEND: string = 'pages/GreetingSendPage';
  static readonly SEARCH: string = 'pages/SearchPage';
  static readonly STATISTICS: string = 'pages/StatisticsPage';
  static readonly SETTINGS: string = 'pages/SettingsPage';
}

/**
 * 缓存Key常量
 */
export class CacheConstants {
  static readonly USER_SETTINGS: string = 'user_settings';
  static readonly CONTACT_LIST: string = 'contact_list';
  static readonly GREETING_LIST: string = 'greeting_list';
  static readonly SEARCH_HISTORY: string = 'search_history';
  static readonly LUNAR_CACHE: string = 'lunar_cache';
  static readonly AI_CONFIG: string = 'ai_config';
}

/**
 * 事件常量
 */
export class EventConstants {
  static readonly CONTACT_UPDATED: string = 'contact_updated';
  static readonly CONTACT_DELETED: string = 'contact_deleted';
  static readonly GREETING_SENT: string = 'greeting_sent';
  static readonly SETTINGS_CHANGED: string = 'settings_changed';
  static readonly THEME_CHANGED: string = 'theme_changed';
}

/**
 * 日志常量（兼容性）
 */
export class LogConstants {
  static readonly TAG_APP: string = 'BirthdayReminder';
  static readonly TAG_SERVICE: string = 'Service';
  static readonly TAG_DATABASE: string = 'Database';
  static readonly TAG_LUNAR: string = 'Lunar';
  static readonly TAG_AI: string = 'AI';
  static readonly DOMAIN_APP: number = 0x0001;
  static readonly DOMAIN_SERVICE: number = 0x0002;
  static readonly DOMAIN_DATABASE: number = 0x0003;
  static readonly DOMAIN_LUNAR: number = 0x0004;
  static readonly DOMAIN_AI: number = 0x0005;
}

/**
 * 存储常量（兼容性）
 */
export class StorageConstants {
  static readonly CONTACTS: string = 'contacts';
  static readonly GREETINGS: string = 'greetings';
  static readonly SETTINGS: string = 'settings';
  static readonly LUNAR_CACHE: string = 'lunar_cache';
  static readonly AI_CONFIG: string = 'ai_config';
  
  // 数据库相关
  static readonly DATABASE_NAME: string = 'birthday_reminder.db';
  static readonly DATABASE_VERSION: number = 1;
  static readonly PREFERENCES_NAME: string = 'birthday_reminder_prefs';
  
  // 表名
  static readonly TABLE_CONTACTS: string = 'contacts';
  static readonly TABLE_GREETINGS: string = 'greetings';
  static readonly TABLE_GREETING_HISTORY: string = 'greeting_history';
  static readonly TABLE_OPERATION_LOGS: string = 'operation_logs';
  
  // 其他存储键
  static readonly SYNC_STATISTICS_KEY: string = 'sync_statistics';
}

/**
 * 业务常量（兼容性）
 */
export class BusinessConstants {
  static readonly MAX_CONTACTS: number = 1000;
  static readonly MAX_GREETINGS: number = 500;
  static readonly REMINDER_DAYS: number = 7;
  static readonly DEFAULT_PAGE_SIZE: number = 20;
  static readonly MAX_EXPORT_RECORDS: number = 5000;
  static readonly MAX_GREETING_LENGTH: number = 500;
  static readonly DEFAULT_INTIMACY_LEVEL: number = 50;
  static readonly SETTINGS_VERSION: number = 1;
}

/**
 * 应用信息（兼容性）
 */
export class AppInfo {
  static readonly NAME: string = AppConstants.APP_NAME;
  static readonly VERSION: string = AppConstants.APP_VERSION;
  static readonly APP_VERSION: string = AppConstants.APP_VERSION;
  static readonly BUILD: string = AppConstants.APP_BUILD;
}

/**
 * 正则表达式常量（兼容性）
 */
export class RegexConstants {
  static readonly EMAIL: string = '^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$';
  static readonly EMAIL_REGEX: string = '^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$';
  static readonly PHONE: string = '^1[3-9]\\d{9}$';
  static readonly PHONE_REGEX: string = '^1[3-9]\\d{9}$';
  static readonly NAME: string = '^[\\u4e00-\\u9fa5a-zA-Z\\s]{1,50}$';
  static readonly CHINESE_NAME_REGEX: string = '^[\\u4e00-\\u9fa5]{1,50}$';
  static readonly ENGLISH_NAME_REGEX: string = '^[a-zA-Z\\s]{1,50}$';
  static readonly MIXED_NAME_REGEX: string = '^[\\u4e00-\\u9fa5a-zA-Z\\s]{1,50}$';
  static readonly DATE_REGEX: string = '^\\d{4}-\\d{2}-\\d{2}$';
  static readonly TIME_REGEX: string = '^\\d{2}:\\d{2}(:\\d{2})?$';
  static readonly URL_REGEX: string = '^https?://[\\w\\-]+(\\.[\\w\\-]+)+([\\w\\-\\.,@?^=%&:/~\\+#]*[\\w\\-\\@?^=%&/~\\+#])?$';
  static readonly VERSION_REGEX: string = '^\\d+\\.\\d+\\.\\d+$';
}
