/**
 * 应用常量定义
 * 定义应用全局使用的常量值
 */

// 应用信息常量
export class AppInfo {
  static readonly APP_NAME = '生日提醒助手';
  static readonly APP_VERSION = '1.0.0';
  static readonly APP_BUILD_NUMBER = '1001';
  static readonly APP_PACKAGE_NAME = 'com.harmonyos.birthdayreminder';
  static readonly APP_AUTHOR = 'HarmonyOS Developer';
  
  // 应用配置
  static readonly MIN_HARMONY_VERSION = '4.0.0';
  static readonly TARGET_HARMONY_VERSION = '5.0.0';
  static readonly COMPILE_SDK_VERSION = 12;
  static readonly MIN_SDK_VERSION = 11;
}

// 存储相关常量
export class StorageConstants {
  // 首选项存储键名
  static readonly PREFERENCES_NAME = 'birthday_reminder_prefs';
  
  // 存储键
  static readonly THEME_MODE = 'theme_mode';
  static readonly LANGUAGE = 'language';
  static readonly NOTIFICATION_ENABLED = 'notification_enabled';
  static readonly REMINDER_TIME = 'reminder_time';
  static readonly ADVANCE_DAYS = 'advance_days';
  static readonly SHOW_LUNAR_CALENDAR = 'show_lunar_calendar';
  static readonly LUNAR_BIRTHDAY_REMINDER = 'lunar_birthday_reminder';
  static readonly AI_CONFIG = 'ai_config';
  static readonly DATA_ENCRYPTION = 'data_encryption';
  static readonly AUTO_BACKUP = 'auto_backup';
  static readonly LAST_BACKUP_TIME = 'last_backup_time';
  static readonly ANIMATION_ENABLED = 'animation_enabled';
  static readonly FONT_SIZE = 'font_size';
  static readonly FIRST_LAUNCH = 'first_launch';
  static readonly USER_GUIDE_SHOWN = 'user_guide_shown';
  
  // 同步相关存储Key
  static readonly USER_PROFILE_KEY = 'user_profile';
  static readonly ACCESS_TOKEN_KEY = 'access_token';
  static readonly REFRESH_TOKEN_KEY = 'refresh_token';
  static readonly SYNC_STATE_KEY = 'sync_state';
  static readonly AUTO_SYNC_CONFIG_KEY = 'auto_sync_config';
  static readonly BACKUP_INFO_PREFIX = 'backup_info_';
  static readonly SYNC_STATISTICS_KEY = 'sync_statistics';
  static readonly CLOUD_CONFIG_KEY = 'cloud_config';
  static readonly ENCRYPTION_CONFIG_KEY = 'encryption_config';
  
  // 国际化相关存储Key
  static readonly I18N_PREFS = 'i18n_prefs';
  static readonly I18N_LANGUAGE = 'i18n_language';
  static readonly I18N_FALLBACK_LANGUAGE = 'i18n_fallback_language';
  static readonly I18N_AUTO_DETECT = 'i18n_auto_detect';
  static readonly I18N_USE_SYSTEM_LOCALE = 'i18n_use_system_locale';
  static readonly I18N_TRANSLATION_CACHE = 'i18n_translation_cache';
  static readonly I18N_REGION = 'i18n_region';
  
  // 游戏化相关存储Key
  static readonly GAME_PREFS = 'game_prefs';
  static readonly USER_GAME_DATA = 'user_game_data';
  static readonly ECONOMY_PREFS = 'economy_prefs';
  static readonly USER_WALLET = 'user_wallet';
  static readonly VIRTUAL_SHOP = 'virtual_shop';
  static readonly ACHIEVEMENT_PROGRESS = 'achievement_progress';
  static readonly DAILY_TASKS = 'daily_tasks';
  static readonly RECOMMENDATION_PREFS = 'recommendation_prefs';
  static readonly USER_BEHAVIOR_DATA = 'user_behavior_data';
  
  // 社区相关存储Key
  static readonly COMMUNITY_PREFS = 'community_prefs';
  static readonly CURRENT_USER = 'current_user';
  static readonly USER_POSTS = 'user_posts';
  static readonly SAVED_POSTS = 'saved_posts';
  static readonly FOLLOWED_TOPICS = 'followed_topics';
  static readonly FOLLOWED_USERS = 'followed_users';
  static readonly COMMUNITY_NOTIFICATIONS = 'community_notifications';
  
  // 数据库相关
  static readonly DATABASE_NAME = 'birthday_reminder.db';
  static readonly DATABASE_VERSION = 1;
  
  // 表名
  static readonly TABLE_CONTACTS = 'contacts';
  static readonly TABLE_GREETINGS = 'greetings';
  static readonly TABLE_GREETING_HISTORY = 'greeting_history';
  static readonly TABLE_SETTINGS = 'settings';
  static readonly TABLE_OPERATION_LOGS = 'operation_logs';
  
  // 文件存储路径
  static readonly BACKUP_DIR = 'backups';
  static readonly AVATAR_DIR = 'avatars';
  static readonly EXPORT_DIR = 'exports';
  static readonly TEMP_DIR = 'temp';
  static readonly LOG_DIR = 'logs';
}

// UI相关常量
export class UIConstants {
  // 页面路由
  static readonly HOME_PAGE = 'pages/main/HomePage';
  static readonly CONTACTS_PAGE = 'pages/main/ContactsPage';
  static readonly CALENDAR_PAGE = 'pages/main/CalendarPage';
  static readonly GREETINGS_PAGE = 'pages/main/GreetingsPage';
  static readonly SETTINGS_PAGE = 'pages/main/SettingsPage';
  static readonly ADD_CONTACT_PAGE = 'pages/contact/AddContactPage';
  static readonly EDIT_CONTACT_PAGE = 'pages/contact/EditContactPage';
  static readonly CONTACT_DETAIL_PAGE = 'pages/contact/ContactDetailPage';
  static readonly THEME_SETTINGS_PAGE = 'pages/settings/ThemeSettingsPage';
  static readonly NOTIFICATION_SETTINGS_PAGE = 'pages/settings/NotificationSettingsPage';
  static readonly AI_SETTINGS_PAGE = 'pages/settings/AISettingsPage';
  static readonly DATA_MANAGEMENT_PAGE = 'pages/settings/DataManagementPage';
  static readonly LANGUAGE_SETTINGS_PAGE = 'pages/settings/LanguageSettingsPage';
  
  // 动画持续时间（毫秒）
  static readonly ANIMATION_DURATION_FAST = 200;
  static readonly ANIMATION_DURATION_NORMAL = 300;
  static readonly ANIMATION_DURATION_SLOW = 500;
  
  // 缓动曲线
  static readonly EASE_OUT_CUBIC = Curve.Cubic;
  static readonly EASE_IN_OUT_CUBIC = Curve.Cubic;
  static readonly EASE_OUT_BACK = Curve.Spring;
  
  // 触觉反馈
  static readonly HAPTIC_LIGHT = 'light';
  static readonly HAPTIC_MEDIUM = 'medium';
  static readonly HAPTIC_HEAVY = 'heavy';
  
  // 布局相关
  static readonly DEFAULT_PADDING = 16;
  static readonly SMALL_PADDING = 8;
  static readonly LARGE_PADDING = 24;
  static readonly BORDER_RADIUS = 8;
  static readonly CARD_BORDER_RADIUS = 12;
  static readonly BUTTON_HEIGHT = 44;
  static readonly LIST_ITEM_HEIGHT = 64;
  static readonly TAB_BAR_HEIGHT = 56;
  
  // 字体大小
  static readonly FONT_SIZE_CAPTION = 12;
  static readonly FONT_SIZE_BODY = 14;
  static readonly FONT_SIZE_SUBHEADING = 16;
  static readonly FONT_SIZE_HEADING = 18;
  static readonly FONT_SIZE_TITLE = 20;
  static readonly FONT_SIZE_LARGE_TITLE = 24;
  
  // 颜色透明度
  static readonly ALPHA_DISABLED = 0.4;
  static readonly ALPHA_PRESSED = 0.6;
  static readonly ALPHA_HOVER = 0.8;
  static readonly ALPHA_OVERLAY = 0.3;
}

// 业务逻辑常量
export class BusinessConstants {
  // 联系人相关
  static readonly MAX_CONTACTS = 1000;
  static readonly MIN_CONTACT_NAME_LENGTH = 1;
  static readonly MAX_CONTACT_NAME_LENGTH = 50;
  static readonly MAX_TAGS_PER_CONTACT = 10;
  static readonly MAX_TAG_LENGTH = 20;
  static readonly DEFAULT_INTIMACY_LEVEL = 3;
  static readonly MIN_INTIMACY_LEVEL = 1;
  static readonly MAX_INTIMACY_LEVEL = 5;
  
  // 生日相关
  static readonly MIN_BIRTH_YEAR = 1900;
  static readonly MAX_BIRTH_YEAR = new Date().getFullYear();
  static readonly DEFAULT_ADVANCE_DAYS = [1, 3, 7];
  static readonly MAX_ADVANCE_DAYS = 30;
  static readonly DEFAULT_REMINDER_TIME = '09:00';
  
  // 祝福语相关
  static readonly MIN_GREETING_LENGTH = 10;
  static readonly MAX_GREETING_LENGTH = 500;
  static readonly MAX_GREETING_TEMPLATES = 100;
  static readonly MAX_GREETING_HISTORY = 1000;
  static readonly DEFAULT_AI_TEMPERATURE = 0.7;
  static readonly DEFAULT_AI_MAX_TOKENS = 200;
  
  // 数据导入导出
  static readonly MAX_IMPORT_FILE_SIZE = 10 * 1024 * 1024; // 10MB
  static readonly MAX_EXPORT_RECORDS = 10000;
  static readonly SUPPORTED_IMPORT_FORMATS = ['.csv', '.json', '.xlsx'];
  static readonly SUPPORTED_EXPORT_FORMATS = ['csv', 'json', 'xlsx'];
  
  // 备份相关
  static readonly MAX_BACKUP_FILES = 10;
  static readonly AUTO_BACKUP_INTERVAL_HOURS = 24;
  static readonly BACKUP_FILE_PREFIX = 'birthday_reminder_backup_';
  
  // 分页相关
  static readonly DEFAULT_PAGE_SIZE = 20;
  static readonly MAX_PAGE_SIZE = 100;
  
  // 搜索相关
  static readonly MIN_SEARCH_LENGTH = 1;
  static readonly SEARCH_DEBOUNCE_DELAY = 300;
}

// 网络相关常量
export class NetworkConstants {
  // HTTP状态码
  static readonly HTTP_OK = 200;
  static readonly HTTP_CREATED = 201;
  static readonly HTTP_BAD_REQUEST = 400;
  static readonly HTTP_UNAUTHORIZED = 401;
  static readonly HTTP_FORBIDDEN = 403;
  static readonly HTTP_NOT_FOUND = 404;
  static readonly HTTP_INTERNAL_SERVER_ERROR = 500;
  
  // 请求超时时间
  static readonly REQUEST_TIMEOUT = 30000; // 30秒
  static readonly CONNECT_TIMEOUT = 10000; // 10秒
  
  // 重试配置
  static readonly MAX_RETRY_ATTEMPTS = 3;
  static readonly RETRY_DELAY = 1000; // 1秒
  
  // AI服务相关
  static readonly AI_REQUEST_TIMEOUT = 60000; // 60秒
  static readonly AI_MAX_RETRY = 2;
  
  // User-Agent
  static readonly USER_AGENT = `BirthdayReminder/${AppInfo.APP_VERSION} (HarmonyOS)`;
}

// 通知相关常量
export class NotificationConstants {
  // 通知ID
  static readonly BIRTHDAY_NOTIFICATION_ID = 1001;
  static readonly ANNIVERSARY_NOTIFICATION_ID = 1002;
  static readonly REMINDER_NOTIFICATION_ID = 1003;
  
  // 通知渠道ID
  static readonly BIRTHDAY_CHANNEL_ID = 'birthday_reminder';
  static readonly ANNIVERSARY_CHANNEL_ID = 'anniversary_reminder';
  static readonly SYSTEM_CHANNEL_ID = 'system_notification';
  
  // 通知渠道名称
  static readonly BIRTHDAY_CHANNEL_NAME = '生日提醒';
  static readonly ANNIVERSARY_CHANNEL_NAME = '纪念日提醒';
  static readonly SYSTEM_CHANNEL_NAME = '系统通知';
  
  // 通知图标
  static readonly NOTIFICATION_ICON = 'app_icon';
  static readonly BIRTHDAY_ICON = 'birthday_cake';
  static readonly ANNIVERSARY_ICON = 'heart';
  
  // 通知声音
  static readonly DEFAULT_SOUND = 'default';
  static readonly BIRTHDAY_SOUND = 'birthday_sound';
  
  // 静默时间
  static readonly DEFAULT_QUIET_START = '22:00';
  static readonly DEFAULT_QUIET_END = '08:00';
}

// 日期格式常量
export class DateFormatConstants {
  // 日期格式
  static readonly DATE_FORMAT_YYYY_MM_DD = 'YYYY-MM-DD';
  static readonly DATE_FORMAT_MM_DD = 'MM-DD';
  static readonly DATE_FORMAT_YYYY_MM_DD_CN = 'YYYY年MM月DD日';
  static readonly DATE_FORMAT_MM_DD_CN = 'MM月DD日';
  static readonly DATE_FORMAT_MM_DD_YYYY = 'MM/DD/YYYY';
  static readonly DATE_FORMAT_DD_MM_YYYY = 'DD/MM/YYYY';
  
  // 时间格式
  static readonly TIME_FORMAT_HH_MM = 'HH:mm';
  static readonly TIME_FORMAT_HH_MM_SS = 'HH:mm:ss';
  static readonly TIME_FORMAT_12H = 'h:mm A';
  
  // 日期时间格式
  static readonly DATETIME_FORMAT = 'YYYY-MM-DD HH:mm:ss';
  static readonly DATETIME_FORMAT_CN = 'YYYY年MM月DD日 HH:mm';
  
  // ISO格式
  static readonly ISO_DATE_FORMAT = 'YYYY-MM-DDTHH:mm:ss.SSSZ';
}

// 日志相关常量
export class LogConstants {
  // 日志标签
  static readonly TAG_APP = 'BirthdayReminder';
  static readonly TAG_DATABASE = 'Database';
  static readonly TAG_NETWORK = 'Network';
  static readonly TAG_UI = 'UI';
  static readonly TAG_NOTIFICATION = 'Notification';
  static readonly TAG_AI = 'AI';
  static readonly TAG_BACKUP = 'Backup';
  static readonly TAG_PERFORMANCE = 'Performance';
  
  // 日志域
  static readonly DOMAIN_APP = 0x0001;
  static readonly DOMAIN_DATABASE = 0x0002;
  static readonly DOMAIN_NETWORK = 0x0003;
  static readonly DOMAIN_UI = 0x0004;
  
  // 日志文件
  static readonly LOG_FILE_MAX_SIZE = 10 * 1024 * 1024; // 10MB
  static readonly LOG_FILE_MAX_COUNT = 5;
}

// 错误相关常量
export class ErrorConstants {
  // 通用错误消息
  static readonly ERROR_UNKNOWN = '未知错误';
  static readonly ERROR_NETWORK = '网络连接失败';
  static readonly ERROR_PERMISSION = '权限不足';
  static readonly ERROR_DATA_NOT_FOUND = '数据不存在';
  static readonly ERROR_INVALID_PARAMETER = '参数错误';
  static readonly ERROR_DATABASE = '数据库操作失败';
  static readonly ERROR_STORAGE = '存储操作失败';
  static readonly ERROR_VALIDATION = '数据验证失败';
  
  // 联系人相关错误
  static readonly ERROR_CONTACT_NOT_FOUND = '联系人不存在';
  static readonly ERROR_CONTACT_NAME_EMPTY = '联系人姓名不能为空';
  static readonly ERROR_CONTACT_NAME_TOO_LONG = '联系人姓名过长';
  static readonly ERROR_INVALID_PHONE = '手机号格式不正确';
  static readonly ERROR_INVALID_EMAIL = '邮箱格式不正确';
  static readonly ERROR_INVALID_BIRTHDAY = '生日日期不正确';
  
  // AI相关错误
  static readonly ERROR_AI_CONFIG_INVALID = 'AI配置无效';
  static readonly ERROR_AI_REQUEST_FAILED = 'AI请求失败';
  static readonly ERROR_AI_RESPONSE_INVALID = 'AI响应格式错误';
  static readonly ERROR_AI_QUOTA_EXCEEDED = 'AI服务配额已用完';
  
  // 文件操作错误
  static readonly ERROR_FILE_NOT_FOUND = '文件不存在';
  static readonly ERROR_FILE_READ_FAILED = '文件读取失败';
  static readonly ERROR_FILE_WRITE_FAILED = '文件写入失败';
  static readonly ERROR_FILE_TOO_LARGE = '文件过大';
  static readonly ERROR_FILE_FORMAT_UNSUPPORTED = '不支持的文件格式';
}

// 成功消息常量
export class SuccessConstants {
  // 通用成功消息
  static readonly SUCCESS_SAVE = '保存成功';
  static readonly SUCCESS_DELETE = '删除成功';
  static readonly SUCCESS_UPDATE = '更新成功';
  static readonly SUCCESS_IMPORT = '导入成功';
  static readonly SUCCESS_EXPORT = '导出成功';
  static readonly SUCCESS_BACKUP = '备份成功';
  static readonly SUCCESS_RESTORE = '恢复成功';
  
  // 联系人相关
  static readonly SUCCESS_CONTACT_ADDED = '联系人添加成功';
  static readonly SUCCESS_CONTACT_UPDATED = '联系人信息已更新';
  static readonly SUCCESS_CONTACT_DELETED = '联系人已删除';
  
  // 祝福语相关
  static readonly SUCCESS_GREETING_GENERATED = '祝福语生成成功';
  static readonly SUCCESS_GREETING_SENT = '祝福语发送成功';
  static readonly SUCCESS_GREETING_COPIED = '祝福语已复制';
  
  // 设置相关
  static readonly SUCCESS_SETTINGS_SAVED = '设置已保存';
  static readonly SUCCESS_THEME_CHANGED = '主题已切换';
  static readonly SUCCESS_NOTIFICATION_UPDATED = '通知设置已更新';
}

// 正则表达式常量
export class RegexConstants {
  // 手机号验证
  static readonly PHONE_REGEX = /^1[3-9]\d{9}$/;
  
  // 邮箱验证
  static readonly EMAIL_REGEX = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
  
  // 中文姓名验证
  static readonly CHINESE_NAME_REGEX = /^[\u4e00-\u9fa5]{2,10}$/;
  
  // 英文姓名验证
  static readonly ENGLISH_NAME_REGEX = /^[a-zA-Z\s]{1,50}$/;
  
  // 混合姓名验证
  static readonly MIXED_NAME_REGEX = /^[\u4e00-\u9fa5a-zA-Z\s]{1,50}$/;
  
  // 日期格式验证
  static readonly DATE_REGEX = /^\d{4}-\d{2}-\d{2}$/;
  
  // 时间格式验证
  static readonly TIME_REGEX = /^([01]?[0-9]|2[0-3]):[0-5][0-9]$/;
  
  // URL验证
  static readonly URL_REGEX = /^https?:\/\/.+/;
  
  // 版本号验证
  static readonly VERSION_REGEX = /^\d+\.\d+\.\d+$/;
}