/**
 * 国际化管理器
 * 提供多语言支持、语言切换、本地化资源管理功能
 */

import { preferences } from '@kit.ArkData';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { Context } from '@kit.AbilityKit';
import { LogConstants, StorageKeys } from '../constants/AppConstants';

/**
 * 支持的语言枚举
 */
export enum SupportedLanguage {
  ZH_CN = 'zh-CN',    // 简体中文
  ZH_TW = 'zh-TW',    // 繁体中文
  EN_US = 'en-US',    // 英语（美国）
  EN_GB = 'en-GB',    // 英语（英国）
  JA_JP = 'ja-JP',    // 日语
  KO_KR = 'ko-KR',    // 韩语
  FR_FR = 'fr-FR',    // 法语
  DE_DE = 'de-DE',    // 德语
  ES_ES = 'es-ES',    // 西班牙语
  IT_IT = 'it-IT',    // 意大利语
  RU_RU = 'ru-RU',    // 俄语
  PT_PT = 'pt-PT',    // 葡萄牙语
  AR_SA = 'ar-SA',    // 阿拉伯语
  HI_IN = 'hi-IN',    // 印地语
  TH_TH = 'th-TH'     // 泰语
}

/**
 * 语言信息接口
 */
export interface LanguageInfo {
  code: SupportedLanguage;
  name: string;
  nativeName: string;
  flag: string;
  rtl: boolean;         // 是否为从右到左的文字
  dateFormat: string;   // 日期格式
  timeFormat: string;   // 时间格式
  currency: string;     // 货币符号
  region: string;       // 地区
}

/**
 * 本地化配置接口
 */
export interface LocaleConfig {
  language: SupportedLanguage;
  fallbackLanguage: SupportedLanguage;
  autoDetect: boolean;
  useSystemLocale: boolean;
  dateFormat?: string;
  timeFormat?: string;
  numberFormat?: string;
}

/**
 * 翻译键值对接口
 */
export interface TranslationKeys {
  [key: string]: string | TranslationKeys;
}

/**
 * 格式化参数接口
 */
export interface FormatParams {
  [key: string]: string | number | Date;
}

export class I18nManager {
  private static instance: I18nManager;
  private currentLanguage: SupportedLanguage = SupportedLanguage.ZH_CN;
  private translations: Map<SupportedLanguage, TranslationKeys> = new Map();
  private context: Context | null = null;
  private preferences: preferences.Preferences | null = null;
  private config: LocaleConfig = {
    language: SupportedLanguage.ZH_CN,
    fallbackLanguage: SupportedLanguage.EN_US,
    autoDetect: true,
    useSystemLocale: true
  };

  // 支持的语言信息
  private supportedLanguages: Map<SupportedLanguage, LanguageInfo> = new Map([
    [SupportedLanguage.ZH_CN, {
      code: SupportedLanguage.ZH_CN,
      name: 'Chinese (Simplified)',
      nativeName: '简体中文',
      flag: '🇨🇳',
      rtl: false,
      dateFormat: 'yyyy年MM月dd日',
      timeFormat: 'HH:mm',
      currency: '¥',
      region: 'China'
    }],
    [SupportedLanguage.ZH_TW, {
      code: SupportedLanguage.ZH_TW,
      name: 'Chinese (Traditional)',
      nativeName: '繁體中文',
      flag: '🇹🇼',
      rtl: false,
      dateFormat: 'yyyy年MM月dd日',
      timeFormat: 'HH:mm',
      currency: 'NT$',
      region: 'Taiwan'
    }],
    [SupportedLanguage.EN_US, {
      code: SupportedLanguage.EN_US,
      name: 'English (US)',
      nativeName: 'English (US)',
      flag: '🇺🇸',
      rtl: false,
      dateFormat: 'MM/dd/yyyy',
      timeFormat: 'hh:mm a',
      currency: '$',
      region: 'United States'
    }],
    [SupportedLanguage.EN_GB, {
      code: SupportedLanguage.EN_GB,
      name: 'English (UK)',
      nativeName: 'English (UK)',
      flag: '🇬🇧',
      rtl: false,
      dateFormat: 'dd/MM/yyyy',
      timeFormat: 'HH:mm',
      currency: '£',
      region: 'United Kingdom'
    }],
    [SupportedLanguage.JA_JP, {
      code: SupportedLanguage.JA_JP,
      name: 'Japanese',
      nativeName: '日本語',
      flag: '🇯🇵',
      rtl: false,
      dateFormat: 'yyyy年MM月dd日',
      timeFormat: 'HH:mm',
      currency: '¥',
      region: 'Japan'
    }],
    [SupportedLanguage.KO_KR, {
      code: SupportedLanguage.KO_KR,
      name: 'Korean',
      nativeName: '한국어',
      flag: '🇰🇷',
      rtl: false,
      dateFormat: 'yyyy년 MM월 dd일',
      timeFormat: 'HH:mm',
      currency: '₩',
      region: 'South Korea'
    }],
    [SupportedLanguage.FR_FR, {
      code: SupportedLanguage.FR_FR,
      name: 'French',
      nativeName: 'Français',
      flag: '🇫🇷',
      rtl: false,
      dateFormat: 'dd/MM/yyyy',
      timeFormat: 'HH:mm',
      currency: '€',
      region: 'France'
    }],
    [SupportedLanguage.DE_DE, {
      code: SupportedLanguage.DE_DE,
      name: 'German',
      nativeName: 'Deutsch',
      flag: '🇩🇪',
      rtl: false,
      dateFormat: 'dd.MM.yyyy',
      timeFormat: 'HH:mm',
      currency: '€',
      region: 'Germany'
    }],
    [SupportedLanguage.ES_ES, {
      code: SupportedLanguage.ES_ES,
      name: 'Spanish',
      nativeName: 'Español',
      flag: '🇪🇸',
      rtl: false,
      dateFormat: 'dd/MM/yyyy',
      timeFormat: 'HH:mm',
      currency: '€',
      region: 'Spain'
    }],
    [SupportedLanguage.IT_IT, {
      code: SupportedLanguage.IT_IT,
      name: 'Italian',
      nativeName: 'Italiano',
      flag: '🇮🇹',
      rtl: false,
      dateFormat: 'dd/MM/yyyy',
      timeFormat: 'HH:mm',
      currency: '€',
      region: 'Italy'
    }],
    [SupportedLanguage.RU_RU, {
      code: SupportedLanguage.RU_RU,
      name: 'Russian',
      nativeName: 'Русский',
      flag: '🇷🇺',
      rtl: false,
      dateFormat: 'dd.MM.yyyy',
      timeFormat: 'HH:mm',
      currency: '₽',
      region: 'Russia'
    }],
    [SupportedLanguage.PT_PT, {
      code: SupportedLanguage.PT_PT,
      name: 'Portuguese',
      nativeName: 'Português',
      flag: '🇵🇹',
      rtl: false,
      dateFormat: 'dd/MM/yyyy',
      timeFormat: 'HH:mm',
      currency: '€',
      region: 'Portugal'
    }],
    [SupportedLanguage.AR_SA, {
      code: SupportedLanguage.AR_SA,
      name: 'Arabic',
      nativeName: 'العربية',
      flag: '🇸🇦',
      rtl: true,
      dateFormat: 'dd/MM/yyyy',
      timeFormat: 'HH:mm',
      currency: '﷼',
      region: 'Saudi Arabia'
    }],
    [SupportedLanguage.HI_IN, {
      code: SupportedLanguage.HI_IN,
      name: 'Hindi',
      nativeName: 'हिन्दी',
      flag: '🇮🇳',
      rtl: false,
      dateFormat: 'dd/MM/yyyy',
      timeFormat: 'HH:mm',
      currency: '₹',
      region: 'India'
    }],
    [SupportedLanguage.TH_TH, {
      code: SupportedLanguage.TH_TH,
      name: 'Thai',
      nativeName: 'ไทย',
      flag: '🇹🇭',
      rtl: false,
      dateFormat: 'dd/MM/yyyy',
      timeFormat: 'HH:mm',
      currency: '฿',
      region: 'Thailand'
    }]
  ]);

  private constructor() {
    this.loadTranslations();
  }

  public static getInstance(): I18nManager {
    if (!I18nManager.instance) {
      I18nManager.instance = new I18nManager();
    }
    return I18nManager.instance;
  }

  /**
   * 初始化国际化管理器
   */
  async initialize(context: Context): Promise<void> {
    try {
      this.context = context;
      this.preferences = await preferences.getPreferences(context, StorageKeys.I18N_PREFS);
      
      // 加载配置
      await this.loadConfig();
      
      // 检测系统语言
      if (this.config.autoDetect) {
        await this.detectSystemLanguage();
      }
      
      // 加载当前语言的翻译
      await this.loadCurrentLanguageTranslations();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `I18nManager initialized with language: ${this.currentLanguage}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to initialize I18nManager: ${error}`);
      throw error;
    }
  }

  /**
   * 获取翻译文本
   */
  t(key: string, params?: FormatParams, fallbackLanguage?: SupportedLanguage): string {
    try {
      // 尝试从当前语言获取翻译
      let translation = this.getTranslationByKey(key, this.currentLanguage);
      
      // 如果没有找到，尝试回退语言
      if (!translation && fallbackLanguage) {
        translation = this.getTranslationByKey(key, fallbackLanguage);
      }
      
      // 如果仍没有找到，使用默认回退语言
      if (!translation) {
        translation = this.getTranslationByKey(key, this.config.fallbackLanguage);
      }
      
      // 如果仍然没有找到，返回key本身
      if (!translation) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
          `Translation not found for key: ${key}`);
        return key;
      }
      
      // 格式化参数
      return this.formatString(translation, params);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to get translation for key ${key}: ${error}`);
      return key;
    }
  }

  /**
   * 切换语言
   */
  async switchLanguage(language: SupportedLanguage): Promise<void> {
    try {
      if (!this.supportedLanguages.has(language)) {
        throw new Error(`Unsupported language: ${language}`);
      }
      
      this.currentLanguage = language;
      this.config.language = language;
      
      // 保存配置
      await this.saveConfig();
      
      // 重新加载翻译
      await this.loadCurrentLanguageTranslations();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Language switched to: ${language}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to switch language: ${error}`);
      throw error;
    }
  }

  /**
   * 获取当前语言
   */
  getCurrentLanguage(): SupportedLanguage {
    return this.currentLanguage;
  }

  /**
   * 获取当前语言信息
   */
  getCurrentLanguageInfo(): LanguageInfo | undefined {
    return this.supportedLanguages.get(this.currentLanguage);
  }

  /**
   * 获取支持的语言列表
   */
  getSupportedLanguages(): LanguageInfo[] {
    return Array.from(this.supportedLanguages.values());
  }

  /**
   * 检查是否支持指定语言
   */
  isLanguageSupported(language: SupportedLanguage): boolean {
    return this.supportedLanguages.has(language);
  }

  /**
   * 格式化日期
   */
  formatDate(date: Date, format?: string): string {
    try {
      const languageInfo = this.getCurrentLanguageInfo();
      const dateFormat = format || languageInfo?.dateFormat || 'yyyy/MM/dd';
      
      const year = date.getFullYear();
      const month = String(date.getMonth() + 1).padStart(2, '0');
      const day = String(date.getDate()).padStart(2, '0');
      
      return dateFormat
        .replace('yyyy', year.toString())
        .replace('MM', month)
        .replace('dd', day);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to format date: ${error}`);
      return date.toLocaleDateString();
    }
  }

  /**
   * 格式化时间
   */
  formatTime(date: Date, format?: string): string {
    try {
      const languageInfo = this.getCurrentLanguageInfo();
      const timeFormat = format || languageInfo?.timeFormat || 'HH:mm';
      
      const hours24 = date.getHours();
      const minutes = String(date.getMinutes()).padStart(2, '0');
      
      if (timeFormat.includes('HH')) {
        // 24小时制
        const hours = String(hours24).padStart(2, '0');
        return timeFormat.replace('HH', hours).replace('mm', minutes);
      } else if (timeFormat.includes('hh')) {
        // 12小时制
        const hours12 = hours24 % 12 || 12;
        const hours = String(hours12).padStart(2, '0');
        const ampm = hours24 >= 12 ? 'PM' : 'AM';
        return timeFormat.replace('hh', hours).replace('mm', minutes).replace('a', ampm);
      }
      
      return `${String(hours24).padStart(2, '0')}:${minutes}`;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to format time: ${error}`);
      return date.toLocaleTimeString();
    }
  }

  /**
   * 格式化数字
   */
  formatNumber(num: number, decimals: number = 0): string {
    try {
      const languageInfo = this.getCurrentLanguageInfo();
      
      // 根据语言使用不同的数字格式
      if (this.currentLanguage === SupportedLanguage.ZH_CN || 
          this.currentLanguage === SupportedLanguage.ZH_TW) {
        // 中文数字格式
        return num.toFixed(decimals);
      }
      
      // 其他语言使用本地化格式
      return num.toLocaleString(this.currentLanguage, {
        minimumFractionDigits: decimals,
        maximumFractionDigits: decimals
      });
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to format number: ${error}`);
      return num.toString();
    }
  }

  /**
   * 获取本地化配置
   */
  getConfig(): LocaleConfig {
    return { ...this.config };
  }

  /**
   * 更新配置
   */
  async updateConfig(newConfig: Partial<LocaleConfig>): Promise<void> {
    try {
      this.config = { ...this.config, ...newConfig };
      await this.saveConfig();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'I18n config updated');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to update i18n config: ${error}`);
      throw error;
    }
  }

  /**
   * 检查是否为RTL语言
   */
  isRTL(language?: SupportedLanguage): boolean {
    const lang = language || this.currentLanguage;
    const languageInfo = this.supportedLanguages.get(lang);
    return languageInfo?.rtl || false;
  }

  // 私有方法

  /**
   * 加载翻译资源
   */
  private async loadTranslations(): Promise<void> {
    // 这里应该从资源文件或网络加载翻译
    // 目前使用硬编码的翻译作为示例
    
    // 简体中文翻译
    this.translations.set(SupportedLanguage.ZH_CN, {
      common: {
        ok: '确定',
        cancel: '取消',
        save: '保存',
        delete: '删除',
        edit: '编辑',
        add: '添加',
        search: '搜索',
        settings: '设置',
        back: '返回',
        next: '下一步',
        previous: '上一步',
        loading: '加载中...',
        error: '错误',
        success: '成功',
        warning: '警告',
        info: '信息'
      },
      app: {
        name: '生日提醒助手',
        description: '贴心的生日提醒应用'
      },
      contact: {
        name: '姓名',
        birthday: '生日',
        relation: '关系',
        phone: '电话',
        email: '邮箱',
        avatar: '头像',
        addContact: '添加联系人',
        editContact: '编辑联系人',
        deleteContact: '删除联系人',
        contactList: '联系人列表',
        noContacts: '暂无联系人'
      },
      birthday: {
        today: '今天',
        tomorrow: '明天',
        thisWeek: '本周',
        thisMonth: '本月',
        upcoming: '即将到来',
        daysLeft: '天后',
        age: '岁',
        birthdayReminder: '生日提醒',
        happyBirthday: '生日快乐',
        sendGreeting: '发送祝福'
      },
      settings: {
        language: '语言',
        theme: '主题',
        notifications: '通知',
        sync: '同步',
        backup: '备份',
        about: '关于',
        privacy: '隐私',
        help: '帮助'
      }
    });

    // 英文翻译
    this.translations.set(SupportedLanguage.EN_US, {
      common: {
        ok: 'OK',
        cancel: 'Cancel',
        save: 'Save',
        delete: 'Delete',
        edit: 'Edit',
        add: 'Add',
        search: 'Search',
        settings: 'Settings',
        back: 'Back',
        next: 'Next',
        previous: 'Previous',
        loading: 'Loading...',
        error: 'Error',
        success: 'Success',
        warning: 'Warning',
        info: 'Info'
      },
      app: {
        name: 'Birthday Reminder',
        description: 'Thoughtful birthday reminder app'
      },
      contact: {
        name: 'Name',
        birthday: 'Birthday',
        relation: 'Relation',
        phone: 'Phone',
        email: 'Email',
        avatar: 'Avatar',
        addContact: 'Add Contact',
        editContact: 'Edit Contact',
        deleteContact: 'Delete Contact',
        contactList: 'Contact List',
        noContacts: 'No contacts'
      },
      birthday: {
        today: 'Today',
        tomorrow: 'Tomorrow',
        thisWeek: 'This Week',
        thisMonth: 'This Month',
        upcoming: 'Upcoming',
        daysLeft: 'days left',
        age: 'years old',
        birthdayReminder: 'Birthday Reminder',
        happyBirthday: 'Happy Birthday',
        sendGreeting: 'Send Greeting'
      },
      settings: {
        language: 'Language',
        theme: 'Theme',
        notifications: 'Notifications',
        sync: 'Sync',
        backup: 'Backup',
        about: 'About',
        privacy: 'Privacy',
        help: 'Help'
      }
    });

    // 其他语言的翻译可以类似地添加
  }

  /**
   * 根据键获取翻译
   */
  private getTranslationByKey(key: string, language: SupportedLanguage): string | undefined {
    const translations = this.translations.get(language);
    if (!translations) return undefined;

    const keys = key.split('.');
    let current: TranslationKeys | string = translations;

    for (const k of keys) {
      if (current && typeof current === 'object' && k in current) {
        current = current[k];
      } else {
        return undefined;
      }
    }

    return typeof current === 'string' ? current : undefined;
  }

  /**
   * 格式化字符串
   */
  private formatString(template: string, params?: FormatParams): string {
    if (!params) return template;

    let result = template;
    for (const [key, value] of Object.entries(params)) {
      const placeholder = `{${key}}`;
      const replacement = typeof value === 'string' ? value : String(value);
      result = result.replace(new RegExp(placeholder, 'g'), replacement);
    }

    return result;
  }

  /**
   * 检测系统语言
   */
  private async detectSystemLanguage(): Promise<void> {
    try {
      // TODO: 获取系统语言
      // const systemLanguage = await getSystemLanguage();
      // 暂时使用硬编码
      const systemLanguage = SupportedLanguage.ZH_CN;
      
      if (this.isLanguageSupported(systemLanguage)) {
        this.currentLanguage = systemLanguage;
        this.config.language = systemLanguage;
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to detect system language: ${error}`);
    }
  }

  /**
   * 加载当前语言的翻译
   */
  private async loadCurrentLanguageTranslations(): Promise<void> {
    try {
      // 如果当前语言的翻译未加载，则加载
      if (!this.translations.has(this.currentLanguage)) {
        await this.loadLanguageTranslations(this.currentLanguage);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load translations for ${this.currentLanguage}: ${error}`);
    }
  }

  /**
   * 加载指定语言的翻译
   */
  private async loadLanguageTranslations(language: SupportedLanguage): Promise<void> {
    try {
      // TODO: 从资源文件或网络加载翻译
      // 这里应该根据语言代码加载相应的翻译文件
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Loading translations for ${language}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load translations for ${language}: ${error}`);
    }
  }

  /**
   * 加载配置
   */
  private async loadConfig(): Promise<void> {
    try {
      if (!this.preferences) return;

      const language = await this.preferences.get(StorageKeys.I18N_LANGUAGE, this.config.language) as SupportedLanguage;
      const fallbackLanguage = await this.preferences.get(StorageKeys.I18N_FALLBACK_LANGUAGE, this.config.fallbackLanguage) as SupportedLanguage;
      const autoDetect = await this.preferences.get(StorageKeys.I18N_AUTO_DETECT, this.config.autoDetect) as boolean;
      const useSystemLocale = await this.preferences.get(StorageKeys.I18N_USE_SYSTEM_LOCALE, this.config.useSystemLocale) as boolean;

      this.config = {
        language,
        fallbackLanguage,
        autoDetect,
        useSystemLocale
      };

      this.currentLanguage = language;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to load i18n config: ${error}`);
    }
  }

  /**
   * 保存配置
   */
  private async saveConfig(): Promise<void> {
    try {
      if (!this.preferences) return;

      await this.preferences.put(StorageKeys.I18N_LANGUAGE, this.config.language);
      await this.preferences.put(StorageKeys.I18N_FALLBACK_LANGUAGE, this.config.fallbackLanguage);
      await this.preferences.put(StorageKeys.I18N_AUTO_DETECT, this.config.autoDetect);
      await this.preferences.put(StorageKeys.I18N_USE_SYSTEM_LOCALE, this.config.useSystemLocale);
      
      await this.preferences.flush();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to save i18n config: ${error}`);
    }
  }

  /**
   * 清理资源
   */
  async cleanup(): Promise<void> {
    try {
      this.translations.clear();
      this.preferences = null;
      this.context = null;
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'I18nManager cleanup completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to cleanup I18nManager: ${error}`);
    }
  }
}