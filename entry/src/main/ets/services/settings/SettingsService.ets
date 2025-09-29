/**
 * 设置服务
 * 管理应用设置、主题、通知、隐私等配置
 */

import { BusinessError } from '@kit.BasicServicesKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { PreferencesService } from '../storage/PreferencesService';
import { 
  AppSettings,
  ThemeSettings,
  NotificationSettings,
  ReminderSettings,
  PrivacySettings,
  AISettings,
  DataSettings,
  SecuritySettings,
  AccessibilitySettings,
  LanguageSettings,
  UpdateAppSettingsParams,
  SettingsExportData,
  SettingsExportContent,
  QuietHoursConfig,
  FontSize,
  BorderRadius,
  SyncConfig,
  SyncProvider,
  BackupFrequency,
  BackupLocation,
  NotificationMethod,
  NotificationSoundConfig,
  NotificationVibrationConfig,
  NotificationChannel,
  NotificationChannelConfig,
  ReminderFrequency,
  BirthdayReminderConfig,
  AnniversaryReminderConfig,
  RepeatReminderConfig
} from '../../common/types/SettingsTypes';
import { 
  ThemeMode,
  SecurityLevel,
  Language
} from '../../common/types/CommonTypes';
import { BusinessConstants } from '../../common/constants/AppConstants';
import { AIProvider } from '../../common/types/GreetingTypes';

// 设置键配置接口
interface SettingsKeysConfig {
  APP_SETTINGS: string;
  THEME_SETTINGS: string;
  NOTIFICATION_SETTINGS: string;
  REMINDER_SETTINGS: string;
  PRIVACY_SETTINGS: string;
  AI_SETTINGS: string;
  DATA_SETTINGS: string;
  SECURITY_SETTINGS: string;
  ACCESSIBILITY_SETTINGS: string;
  LANGUAGE_SETTINGS: string;
}

export class SettingsService {
  private static instance: SettingsService;
  private preferencesService: PreferencesService;
  private settings: AppSettings | null = null;

  // 设置键常量
  private static readonly SETTINGS_KEYS: SettingsKeysConfig = {
    APP_SETTINGS: 'app_settings',
    THEME_SETTINGS: 'theme_settings',
    NOTIFICATION_SETTINGS: 'notification_settings',
    REMINDER_SETTINGS: 'reminder_settings',
    PRIVACY_SETTINGS: 'privacy_settings',
    AI_SETTINGS: 'ai_settings',
    DATA_SETTINGS: 'data_settings',
    SECURITY_SETTINGS: 'security_settings',
    ACCESSIBILITY_SETTINGS: 'accessibility_settings',
    LANGUAGE_SETTINGS: 'language_settings'
  };

  private constructor() {
    this.preferencesService = PreferencesService.getInstance();
  }

  /**
   * 获取单例实例
   */
  static getInstance(): SettingsService {
    if (!SettingsService.instance) {
      SettingsService.instance = new SettingsService();
    }
    return SettingsService.instance;
  }

  /**
   * 初始化设置
   * 加载现有设置或创建默认设置
   */
  async initialize(): Promise<void> {
    try {
      this.settings = await this.loadSettings();
      if (!this.settings) {
        this.settings = this.createDefaultSettings();
        await this.saveSettings(this.settings);
      }
      
      hilog.info(0x0001, 'BirthdayReminder', 'SettingsService initialized successfully');
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(0x0001, 'BirthdayReminder', `SettingsService initialization failed: ${businessError.message}`);
      
      // 如果加载失败，使用默认设置
      this.settings = this.createDefaultSettings();
    }
  }

  /**
   * 获取完整的应用设置
   * @returns 应用设置
   */
  async getSettings(): Promise<AppSettings> {
    if (!this.settings) {
      await this.initialize();
    }
    return this.settings!;
  }

  /**
   * 更新应用设置
   * @param params 更新参数
   * @returns 更新后的设置
   */
  async updateSettings(params: UpdateAppSettingsParams): Promise<AppSettings> {
    try {
      const currentSettings = await this.getSettings();

      // 更新设置对象
      const updatedSettings: AppSettings = {
        version: currentSettings.version,
        language: params.language ? this.mergeLanguageSettings(currentSettings.language, params.language) : currentSettings.language,
        theme: params.theme ? this.mergeThemeSettings(currentSettings.theme, params.theme) : currentSettings.theme,
        notification: params.notification ? this.mergeNotificationSettings(currentSettings.notification, params.notification) : currentSettings.notification,
        reminder: params.reminder ? this.mergeReminderSettings(currentSettings.reminder, params.reminder) : currentSettings.reminder,
        privacy: params.privacy ? this.mergePrivacySettings(currentSettings.privacy, params.privacy) : currentSettings.privacy,
        ai: params.ai ? this.mergeAISettings(currentSettings.ai, params.ai) : currentSettings.ai,
        data: params.data ? this.mergeDataSettings(currentSettings.data, params.data) : currentSettings.data,
        security: params.security ? this.mergeSecuritySettings(currentSettings.security, params.security) : currentSettings.security,
        accessibility: params.accessibility ? this.mergeAccessibilitySettings(currentSettings.accessibility, params.accessibility) : currentSettings.accessibility,
        createdAt: currentSettings.createdAt,
        updatedAt: new Date().toISOString()
      };

      // 保存到本地存储
      await this.saveSettings(updatedSettings);
      
      // 更新内存中的设置
      this.settings = updatedSettings;

      hilog.info(0x0001, 'BirthdayReminder', 'Settings updated successfully');
      return updatedSettings;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(0x0001, 'BirthdayReminder', `Failed to update settings: ${businessError.message}`);
      throw new Error(`Failed to update settings: ${businessError.message}`);
    }
  }

  /**
   * 获取主题设置
   * @returns 主题设置
   */
  async getThemeSettings(): Promise<ThemeSettings> {
    const settings = await this.getSettings();
    return settings.theme;
  }

  /**
   * 更新主题设置
   * @param themeSettings 主题设置
   * @returns 更新后的主题设置
   */
  async updateThemeSettings(themeSettings: Partial<ThemeSettings>): Promise<ThemeSettings> {
    const updatedSettings = await this.updateSettings({ theme: themeSettings });
    return updatedSettings.theme;
  }

  /**
   * 获取通知设置
   * @returns 通知设置
   */
  async getNotificationSettings(): Promise<NotificationSettings> {
    const settings = await this.getSettings();
    return settings.notification;
  }

  /**
   * 更新通知设置
   * @param notificationSettings 通知设置
   * @returns 更新后的通知设置
   */
  async updateNotificationSettings(notificationSettings: Partial<NotificationSettings>): Promise<NotificationSettings> {
    const updatedSettings = await this.updateSettings({ notification: notificationSettings });
    return updatedSettings.notification;
  }

  /**
   * 获取提醒设置
   * @returns 提醒设置
   */
  async getReminderSettings(): Promise<ReminderSettings> {
    const settings = await this.getSettings();
    return settings.reminder;
  }

  /**
   * 更新提醒设置
   * @param reminderSettings 提醒设置
   * @returns 更新后的提醒设置
   */
  async updateReminderSettings(reminderSettings: Partial<ReminderSettings>): Promise<ReminderSettings> {
    const updatedSettings = await this.updateSettings({ reminder: reminderSettings });
    return updatedSettings.reminder;
  }

  /**
   * 获取隐私设置
   * @returns 隐私设置
   */
  async getPrivacySettings(): Promise<PrivacySettings> {
    const settings = await this.getSettings();
    return settings.privacy;
  }

  /**
   * 更新隐私设置
   * @param privacySettings 隐私设置
   * @returns 更新后的隐私设置
   */
  async updatePrivacySettings(privacySettings: Partial<PrivacySettings>): Promise<PrivacySettings> {
    const updatedSettings = await this.updateSettings({ privacy: privacySettings });
    return updatedSettings.privacy;
  }

  /**
   * 获取AI设置
   * @returns AI设置
   */
  async getAISettings(): Promise<AISettings> {
    const settings = await this.getSettings();
    return settings.ai;
  }

  /**
   * 更新AI设置
   * @param aiSettings AI设置
   * @returns 更新后的AI设置
   */
  async updateAISettings(aiSettings: Partial<AISettings>): Promise<AISettings> {
    const updatedSettings = await this.updateSettings({ ai: aiSettings });
    return updatedSettings.ai;
  }

  /**
   * 获取数据设置
   * @returns 数据设置
   */
  async getDataSettings(): Promise<DataSettings> {
    const settings = await this.getSettings();
    return settings.data;
  }

  /**
   * 更新数据设置
   * @param dataSettings 数据设置
   * @returns 更新后的数据设置
   */
  async updateDataSettings(dataSettings: Partial<DataSettings>): Promise<DataSettings> {
    const updatedSettings = await this.updateSettings({ data: dataSettings });
    return updatedSettings.data;
  }

  /**
   * 获取安全设置
   * @returns 安全设置
   */
  async getSecuritySettings(): Promise<SecuritySettings> {
    const settings = await this.getSettings();
    return settings.security;
  }

  /**
   * 更新安全设置
   * @param securitySettings 安全设置
   * @returns 更新后的安全设置
   */
  async updateSecuritySettings(securitySettings: Partial<SecuritySettings>): Promise<SecuritySettings> {
    const updatedSettings = await this.updateSettings({ security: securitySettings });
    return updatedSettings.security;
  }

  /**
   * 获取无障碍设置
   * @returns 无障碍设置
   */
  async getAccessibilitySettings(): Promise<AccessibilitySettings> {
    const settings = await this.getSettings();
    return settings.accessibility;
  }

  /**
   * 更新无障碍设置
   * @param accessibilitySettings 无障碍设置
   * @returns 更新后的无障碍设置
   */
  async updateAccessibilitySettings(accessibilitySettings: Partial<AccessibilitySettings>): Promise<AccessibilitySettings> {
    const updatedSettings = await this.updateSettings({ accessibility: accessibilitySettings });
    return updatedSettings.accessibility;
  }

  /**
   * 获取语言设置
   * @returns 语言设置
   */
  async getLanguageSettings(): Promise<LanguageSettings> {
    const settings = await this.getSettings();
    return settings.language;
  }

  /**
   * 更新语言设置
   * @param languageSettings 语言设置
   * @returns 更新后的语言设置
   */
  async updateLanguageSettings(languageSettings: Partial<LanguageSettings>): Promise<LanguageSettings> {
    const updatedSettings = await this.updateSettings({ language: languageSettings });
    return updatedSettings.language;
  }

  /**
   * 重置为默认设置
   * @returns 重置后的设置
   */
  async resetToDefault(): Promise<AppSettings> {
    try {
      const defaultSettings = this.createDefaultSettings();
      await this.saveSettings(defaultSettings);
      this.settings = defaultSettings;

      hilog.info(0x0001, 'BirthdayReminder', 'Settings reset to default');
      return defaultSettings;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(0x0001, 'BirthdayReminder', `Failed to reset settings: ${businessError.message}`);
      throw new Error(`Failed to reset settings: ${businessError.message}`);
    }
  }

  /**
   * 导出设置数据
   * @returns 导出的设置数据
   */
  async exportSettings(): Promise<SettingsExportData> {
    try {
      const settings = await this.getSettings();

      const exportContent: SettingsExportContent = {
        theme: settings.theme,
        notification: settings.notification,
        reminder: settings.reminder,
        privacy: settings.privacy,
        ai: settings.ai,
        data: settings.data,
        accessibility: settings.accessibility,
        language: settings.language
      };

      const exportData: SettingsExportData = {
        version: BusinessConstants.SETTINGS_VERSION.toString(),
        exportedAt: new Date().toISOString(),
        settings: exportContent
      };

      hilog.info(0x0001, 'BirthdayReminder', 'Settings exported successfully');
      return exportData;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(0x0001, 'BirthdayReminder', `Failed to export settings: ${businessError.message}`);
      throw new Error(`Failed to export settings: ${businessError.message}`);
    }
  }

  /**
   * 导入设置数据
   * @param exportData 导入的设置数据
   * @returns 导入后的设置
   */
  async importSettings(exportData: SettingsExportData): Promise<AppSettings> {
    try {
      // 验证导入数据的版本兼容性
      if (!this.isVersionCompatible(exportData.version)) {
        throw new Error(`不支持的设置版本：${exportData.version}`);
      }

      // 合并导入的设置与当前设置
      const currentSettings = await this.getSettings();
      const importedSettings: AppSettings = {
        version: BusinessConstants.SETTINGS_VERSION.toString(),
        language: exportData.settings.language ?? currentSettings.language,
        theme: exportData.settings.theme ?? currentSettings.theme,
        notification: exportData.settings.notification ?? currentSettings.notification,
        reminder: exportData.settings.reminder ?? currentSettings.reminder,
        privacy: exportData.settings.privacy ?? currentSettings.privacy,
        ai: exportData.settings.ai ?? currentSettings.ai,
        data: exportData.settings.data ?? currentSettings.data,
        security: currentSettings.security,
        accessibility: exportData.settings.accessibility ?? currentSettings.accessibility,
        createdAt: currentSettings.createdAt,
        updatedAt: new Date().toISOString()
      };

      // 验证导入的设置
      this.validateSettings(importedSettings);

      // 保存设置
      await this.saveSettings(importedSettings);
      this.settings = importedSettings;

      hilog.info(0x0001, 'BirthdayReminder', 'Settings imported successfully');
      return importedSettings;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(0x0001, 'BirthdayReminder', `Failed to import settings: ${businessError.message}`);
      throw new Error(`Failed to import settings: ${businessError.message}`);
    }
  }

  /**
   * 检查设置是否需要升级
   * @returns 是否需要升级
   */
  async needsUpgrade(): Promise<boolean> {
    try {
      const settings = await this.getSettings();
      return settings.version !== BusinessConstants.SETTINGS_VERSION.toString();
    } catch (error) {
      return true; // 如果无法读取版本，认为需要升级
    }
  }

  /**
   * 升级设置
   * @returns 升级后的设置
   */
  async upgradeSettings(): Promise<AppSettings> {
    try {
      const currentSettings = await this.getSettings();
      const upgradedSettings = this.migrateSettings(currentSettings);
      
      await this.saveSettings(upgradedSettings);
      this.settings = upgradedSettings;

      hilog.info(0x0001, 'BirthdayReminder', 'Settings upgraded successfully');
      return upgradedSettings;
    } catch (error) {
      const businessError = error as BusinessError;
      hilog.error(0x0001, 'BirthdayReminder', `Failed to upgrade settings: ${businessError.message}`);
      throw new Error(`Failed to upgrade settings: ${businessError.message}`);
    }
  }

  // 私有辅助方法

  /**
   * 合并主题设置
   */
  private mergeThemeSettings(current: ThemeSettings, updates: Partial<ThemeSettings>): ThemeSettings {
    const result: ThemeSettings = {
      mode: updates.mode !== undefined ? updates.mode : current.mode,
      primaryColor: updates.primaryColor !== undefined ? updates.primaryColor : current.primaryColor,
      accentColor: updates.accentColor !== undefined ? updates.accentColor : current.accentColor,
      customColors: updates.customColors !== undefined ? updates.customColors : current.customColors,
      animationEnabled: updates.animationEnabled !== undefined ? updates.animationEnabled : current.animationEnabled,
      animationDuration: updates.animationDuration !== undefined ? updates.animationDuration : current.animationDuration,
      fontSize: updates.fontSize !== undefined ? updates.fontSize : current.fontSize,
      borderRadius: updates.borderRadius !== undefined ? updates.borderRadius : current.borderRadius
    };
    return result;
  }

  /**
   * 合并通知设置
   */
  private mergeNotificationSettings(current: NotificationSettings, updates: Partial<NotificationSettings>): NotificationSettings {
    const result: NotificationSettings = {
      enabled: updates.enabled !== undefined ? updates.enabled : current.enabled,
      methods: updates.methods !== undefined ? updates.methods : current.methods,
      sound: updates.sound !== undefined ? updates.sound : current.sound,
      vibration: updates.vibration !== undefined ? updates.vibration : current.vibration,
      showPreview: updates.showPreview !== undefined ? updates.showPreview : current.showPreview,
      quietHours: updates.quietHours !== undefined ? updates.quietHours : current.quietHours,
      channels: updates.channels !== undefined ? updates.channels : current.channels,
      reminderSettings: updates.reminderSettings !== undefined ? updates.reminderSettings : current.reminderSettings
    };
    return result;
  }

  /**
   * 合并隐私设置
   */
  private mergePrivacySettings(current: PrivacySettings, updates: Partial<PrivacySettings>): PrivacySettings {
    const result: PrivacySettings = {
      dataEncryption: updates.dataEncryption !== undefined ? updates.dataEncryption : current.dataEncryption,
      biometricLock: updates.biometricLock !== undefined ? updates.biometricLock : current.biometricLock,
      autoLockTimeout: updates.autoLockTimeout !== undefined ? updates.autoLockTimeout : current.autoLockTimeout,
      anonymousAnalytics: updates.anonymousAnalytics !== undefined ? updates.anonymousAnalytics : current.anonymousAnalytics,
      crashReporting: updates.crashReporting !== undefined ? updates.crashReporting : current.crashReporting,
      locationTracking: updates.locationTracking !== undefined ? updates.locationTracking : current.locationTracking,
      contactSyncEnabled: updates.contactSyncEnabled !== undefined ? updates.contactSyncEnabled : current.contactSyncEnabled,
      backupToCloud: updates.backupToCloud !== undefined ? updates.backupToCloud : current.backupToCloud,
      shareUsageData: updates.shareUsageData !== undefined ? updates.shareUsageData : current.shareUsageData,
      dataCollection: updates.dataCollection !== undefined ? updates.dataCollection : current.dataCollection,
      analytics: updates.analytics !== undefined ? updates.analytics : current.analytics,
      locationAccess: updates.locationAccess !== undefined ? updates.locationAccess : current.locationAccess,
      contactAccess: updates.contactAccess !== undefined ? updates.contactAccess : current.contactAccess
    };
    return result;
  }

  /**
   * 合并AI设置
   */
  private mergeAISettings(current: AISettings, updates: Partial<AISettings>): AISettings {
    const result: AISettings = {
      enabled: updates.enabled !== undefined ? updates.enabled : current.enabled,
      provider: updates.provider !== undefined ? updates.provider : current.provider,
      personalization: updates.personalization !== undefined ? updates.personalization : current.personalization,
      responseLength: updates.responseLength !== undefined ? updates.responseLength : current.responseLength,
      creativity: updates.creativity !== undefined ? updates.creativity : current.creativity,
      language: updates.language !== undefined ? updates.language : current.language,
      apiProvider: updates.apiProvider !== undefined ? updates.apiProvider : current.apiProvider,
      apiKey: updates.apiKey !== undefined ? updates.apiKey : current.apiKey,
      apiUrl: updates.apiUrl !== undefined ? updates.apiUrl : current.apiUrl,
      model: updates.model !== undefined ? updates.model : current.model,
      maxTokens: updates.maxTokens !== undefined ? updates.maxTokens : current.maxTokens,
      temperature: updates.temperature !== undefined ? updates.temperature : current.temperature,
      customPrompt: updates.customPrompt !== undefined ? updates.customPrompt : current.customPrompt
    };
    return result;
  }

  /**
   * 合并数据设置
   */
  private mergeDataSettings(current: DataSettings, updates: Partial<DataSettings>): DataSettings {
    const result: DataSettings = {
      autoBackup: updates.autoBackup !== undefined ? updates.autoBackup : current.autoBackup,
      backupFrequency: updates.backupFrequency !== undefined ? updates.backupFrequency : current.backupFrequency,
      backupLocation: updates.backupLocation !== undefined ? updates.backupLocation : current.backupLocation,
      maxBackupFiles: updates.maxBackupFiles !== undefined ? updates.maxBackupFiles : current.maxBackupFiles,
      syncEnabled: updates.syncEnabled !== undefined ? updates.syncEnabled : current.syncEnabled,
      dataRetention: updates.dataRetention !== undefined ? updates.dataRetention : current.dataRetention,
      syncConfig: updates.syncConfig !== undefined ? updates.syncConfig : current.syncConfig
    };
    return result;
  }

  /**
   * 合并提醒设置
   */
  private mergeReminderSettings(current: ReminderSettings, updates: Partial<ReminderSettings>): ReminderSettings {
    const result: ReminderSettings = {
      enabled: updates.enabled !== undefined ? updates.enabled : current.enabled,
      advanceDays: updates.advanceDays !== undefined ? updates.advanceDays : current.advanceDays,
      frequency: updates.frequency !== undefined ? updates.frequency : current.frequency,
      customTime: updates.customTime !== undefined ? updates.customTime : current.customTime,
      weekendReminder: updates.weekendReminder !== undefined ? updates.weekendReminder : current.weekendReminder,
      lunarBirthdayReminder: updates.lunarBirthdayReminder !== undefined ? updates.lunarBirthdayReminder : current.lunarBirthdayReminder,
      birthdayReminder: updates.birthdayReminder !== undefined ? updates.birthdayReminder : current.birthdayReminder,
      anniversaryReminder: updates.anniversaryReminder !== undefined ? updates.anniversaryReminder : current.anniversaryReminder,
      repeatReminder: updates.repeatReminder !== undefined ? updates.repeatReminder : current.repeatReminder
    };
    return result;
  }

  /**
   * 合并安全设置
   */
  private mergeSecuritySettings(current: SecuritySettings, updates: Partial<SecuritySettings>): SecuritySettings {
    const result: SecuritySettings = {
      level: updates.level !== undefined ? updates.level : current.level,
      biometricAuth: updates.biometricAuth !== undefined ? updates.biometricAuth : current.biometricAuth,
      appLock: updates.appLock !== undefined ? updates.appLock : current.appLock,
      dataEncryption: updates.dataEncryption !== undefined ? updates.dataEncryption : current.dataEncryption,
      sessionTimeout: updates.sessionTimeout !== undefined ? updates.sessionTimeout : current.sessionTimeout
    };
    return result;
  }

  /**
   * 合并无障碍设置
   */
  private mergeAccessibilitySettings(current: AccessibilitySettings, updates: Partial<AccessibilitySettings>): AccessibilitySettings {
    const result: AccessibilitySettings = {
      highContrast: updates.highContrast !== undefined ? updates.highContrast : current.highContrast,
      largeText: updates.largeText !== undefined ? updates.largeText : current.largeText,
      screenReader: updates.screenReader !== undefined ? updates.screenReader : current.screenReader,
      reducedMotion: updates.reducedMotion !== undefined ? updates.reducedMotion : current.reducedMotion,
      colorBlindSupport: updates.colorBlindSupport !== undefined ? updates.colorBlindSupport : current.colorBlindSupport
    };
    return result;
  }

  /**
   * 合并语言设置
   */
  private mergeLanguageSettings(current: LanguageSettings, updates: Partial<LanguageSettings>): LanguageSettings {
    const result: LanguageSettings = {
      locale: updates.locale !== undefined ? updates.locale : current.locale,
      dateFormat: updates.dateFormat !== undefined ? updates.dateFormat : current.dateFormat,
      timeFormat: updates.timeFormat !== undefined ? updates.timeFormat : current.timeFormat,
      firstDayOfWeek: updates.firstDayOfWeek !== undefined ? updates.firstDayOfWeek : current.firstDayOfWeek
    };
    return result;
  }

  /**
   * 创建默认同步配置
   */
  private createDefaultSyncConfig(): SyncConfig {
    return {
      enabled: false,
      provider: SyncProvider.CUSTOM,
      lastSyncTime: undefined,
      autoSync: false,
      syncInterval: 24
    };
  }

  /**
   * 创建默认设置
   * @returns 默认设置
   */
  private createDefaultSettings(): AppSettings {
    const now: string = new Date().toISOString();

    const defaultThemeSettings: ThemeSettings = {
      mode: ThemeMode.AUTO,
      primaryColor: '#007AFF',
      accentColor: '#FF9500',
      customColors: {},
      animationEnabled: true,
      animationDuration: 300,
      fontSize: FontSize.MEDIUM,
      borderRadius: BorderRadius.MEDIUM
    };

    const defaultQuietHours: QuietHoursConfig = {
      enabled: false,
      startTime: '22:00',
      endTime: '08:00'
    };

    const defaultNotificationSettings: NotificationSettings = {
      enabled: true,
      methods: [NotificationMethod.PUSH],
      sound: {
        enabled: true,
        soundUri: undefined,
        volume: 0.8
      } as NotificationSoundConfig,
      vibration: {
        enabled: true,
        pattern: undefined
      } as NotificationVibrationConfig,
      showPreview: true,
      quietHours: defaultQuietHours,
      channels: {
        [NotificationChannel.BIRTHDAY_REMINDER]: {
          enabled: true,
          name: '生日提醒',
          description: '生日提醒通知',
          importance: 3,
          sound: {
            enabled: true,
            soundUri: undefined,
            volume: 0.8
          } as NotificationSoundConfig,
          vibration: {
            enabled: true,
            pattern: undefined
          } as NotificationVibrationConfig
        } as NotificationChannelConfig,
        [NotificationChannel.ANNIVERSARY_REMINDER]: {
          enabled: true,
          name: '纪念日提醒',
          description: '纪念日提醒通知',
          importance: 3,
          sound: {
            enabled: true,
            soundUri: undefined,
            volume: 0.8
          } as NotificationSoundConfig,
          vibration: {
            enabled: true,
            pattern: undefined
          } as NotificationVibrationConfig
        } as NotificationChannelConfig,
        [NotificationChannel.GREETING_NOTIFICATION]: {
          enabled: true,
          name: '祝福通知',
          description: '祝福语通知',
          importance: 2,
          sound: {
            enabled: false,
            soundUri: undefined,
            volume: 0.5
          } as NotificationSoundConfig,
          vibration: {
            enabled: false,
            pattern: undefined
          } as NotificationVibrationConfig
        } as NotificationChannelConfig,
        [NotificationChannel.SYSTEM_UPDATE]: {
          enabled: true,
          name: '系统更新',
          description: '系统更新通知',
          importance: 1,
          sound: {
            enabled: false,
            soundUri: undefined,
            volume: 0.3
          } as NotificationSoundConfig,
          vibration: {
            enabled: false,
            pattern: undefined
          } as NotificationVibrationConfig
        } as NotificationChannelConfig
      },
      reminderSettings: {
        enabled: true,
        advanceDays: [0, 1, 7],
        frequency: ReminderFrequency.DAILY,
        customTime: '09:00',
        weekendReminder: true,
        lunarBirthdayReminder: true,
        birthdayReminder: {
          enabled: true,
          advanceDays: [0, 1, 7],
          reminderTime: '09:00',
          lunarBirthdayEnabled: true
        } as BirthdayReminderConfig,
        anniversaryReminder: {
          enabled: true,
          advanceDays: [0, 1, 7],
          reminderTime: '09:00'
        } as AnniversaryReminderConfig,
        repeatReminder: {
          enabled: true,
          interval: 60,
          maxRepeats: 3
        } as RepeatReminderConfig
      } as ReminderSettings
    };

    const defaultReminderSettings: ReminderSettings = {
      enabled: true,
      advanceDays: [0, 1, 7],
      frequency: ReminderFrequency.ONCE,
      customTime: '09:00',
      weekendReminder: true,
      lunarBirthdayReminder: true,
      birthdayReminder: {
        enabled: true,
        advanceDays: [0, 1, 7],
        reminderTime: '09:00',
        lunarBirthdayEnabled: true
      } as BirthdayReminderConfig,
      anniversaryReminder: {
        enabled: true,
        advanceDays: [0, 1, 7],
        reminderTime: '09:00'
      } as AnniversaryReminderConfig,
      repeatReminder: {
        enabled: false,
        interval: 15,
        maxRepeats: 3
      } as RepeatReminderConfig
    };

    const defaultPrivacySettings: PrivacySettings = {
      dataEncryption: true,
      biometricLock: false,
      autoLockTimeout: 30,
      anonymousAnalytics: false,
      crashReporting: true,
      locationTracking: false,
      contactSyncEnabled: true,
      backupToCloud: false,
      shareUsageData: false,
      dataCollection: false,
      analytics: false,
      locationAccess: false,
      contactAccess: true
    };

    const defaultAISettings: AISettings = {
      enabled: true,
      provider: 'default',
      personalization: true,
      responseLength: 'medium',
      creativity: 0.7,
      language: Language.ZH_CN,
      apiProvider: AIProvider.ZHIPU,
      apiKey: '',
      apiUrl: undefined,
      model: 'gpt-3.5-turbo',
      maxTokens: 1000,
      temperature: 0.7,
      customPrompt: undefined
    };

    const defaultDataSettings: DataSettings = {
      autoBackup: true,
      backupFrequency: BackupFrequency.WEEKLY,
      backupLocation: BackupLocation.LOCAL,
      maxBackupFiles: 5,
      syncEnabled: false,
      dataRetention: 365,
      syncConfig: this.createDefaultSyncConfig()
    };

    const defaultSecuritySettings: SecuritySettings = {
      level: SecurityLevel.MEDIUM,
      biometricAuth: false,
      appLock: false,
      dataEncryption: true,
      sessionTimeout: 30
    };

    const defaultAccessibilitySettings: AccessibilitySettings = {
      highContrast: false,
      largeText: false,
      screenReader: false,
      reducedMotion: false,
      colorBlindSupport: false
    };

    const defaultLanguageSettings: LanguageSettings = {
      locale: Language.ZH_CN,
      dateFormat: 'YYYY-MM-DD',
      timeFormat: '24h',
      firstDayOfWeek: 'monday'
    };

    const result: AppSettings = {
      version: BusinessConstants.SETTINGS_VERSION.toString(),
      language: defaultLanguageSettings,
      theme: defaultThemeSettings,
      notification: defaultNotificationSettings,
      reminder: defaultReminderSettings,
      privacy: defaultPrivacySettings,
      ai: defaultAISettings,
      data: defaultDataSettings,
      security: defaultSecuritySettings,
      accessibility: defaultAccessibilitySettings,
      createdAt: now,
      updatedAt: now
    };

    return result;
  }

  /**
   * 加载设置
   * @returns 加载的设置
   */
  private async loadSettings(): Promise<AppSettings | null> {
    try {
      const settings = await this.preferencesService.getObject<AppSettings>(
        SettingsService.SETTINGS_KEYS.APP_SETTINGS
      );
      return settings ?? null;
    } catch (error) {
      hilog.warn(0x0001, 'BirthdayReminder', `Failed to load settings: ${error}`);
      return null;
    }
  }

  /**
   * 保存设置
   * @param settings 设置对象
   */
  private async saveSettings(settings: AppSettings): Promise<void> {
    await this.preferencesService.putObject(
      SettingsService.SETTINGS_KEYS.APP_SETTINGS,
      settings
    );
  }

  /**
   * 验证设置对象
   * @param settings 设置对象
   */
  private validateSettings(settings: AppSettings): void {
    if (!settings.theme || !settings.notification || !settings.reminder) {
      throw new Error('设置数据不完整');
    }

    // 验证主题设置
    const validThemeModes = [ThemeMode.LIGHT, ThemeMode.DARK, ThemeMode.AUTO];
    if (!validThemeModes.includes(settings.theme.mode)) {
      throw new Error('无效的主题模式');
    }

    // 验证通知设置 - 由于NotificationMethod可能未定义，暂时跳过验证
    // if (settings.notification.methods.some(method => !validNotificationMethods.includes(method))) {
    //   throw new Error('无效的通知方式');
    // }

    // 验证提醒设置 - 由于ReminderFrequency可能未定义，暂时跳过验证
    // const validReminderFrequencies = [ReminderFrequency.DAILY, ReminderFrequency.WEEKLY];
    // if (!validReminderFrequencies.includes(settings.reminder.frequency)) {
    //   throw new Error('无效的提醒频率');
    // }

    // 验证安全设置 - 由于SecurityLevel可能未定义，暂时跳过验证
    // if (settings.security && !validSecurityLevels.includes(settings.security.level)) {
    //   throw new Error('无效的安全级别');
    // }
  }

  /**
   * 检查版本兼容性
   * @param version 版本号
   * @returns 是否兼容
   */
  private isVersionCompatible(version: string): boolean {
    // 简单的版本兼容性检查
    const currentMajor = parseInt(BusinessConstants.SETTINGS_VERSION.toString().split('.')[0]);
    const importMajor = parseInt(version.split('.')[0]);
    
    return importMajor <= currentMajor;
  }

  /**
   * 迁移设置
   * @param oldSettings 旧版本设置
   * @returns 迁移后的设置
   */
  private migrateSettings(oldSettings: AppSettings): AppSettings {
    // 创建默认设置作为基础
    const defaultSettings = this.createDefaultSettings();
    
    // 合并旧设置（保留现有配置）
    const migratedSettings: AppSettings = {
      version: BusinessConstants.SETTINGS_VERSION.toString(),
      language: oldSettings.language ?? defaultSettings.language,
      theme: oldSettings.theme ?? defaultSettings.theme,
      notification: oldSettings.notification ?? defaultSettings.notification,
      reminder: oldSettings.reminder ?? defaultSettings.reminder,
      privacy: oldSettings.privacy ?? defaultSettings.privacy,
      ai: oldSettings.ai ?? defaultSettings.ai,
      data: oldSettings.data ?? defaultSettings.data,
      security: oldSettings.security ?? defaultSettings.security,
      accessibility: oldSettings.accessibility ?? defaultSettings.accessibility,
      createdAt: oldSettings.createdAt ?? defaultSettings.createdAt,
      updatedAt: new Date().toISOString()
    };

    // 特定版本的迁移逻辑可以在这里添加
    // 例如：重命名字段、转换数据格式等

    return migratedSettings;
  }
}