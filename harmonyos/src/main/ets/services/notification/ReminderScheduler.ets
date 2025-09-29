/**
 * 提醒调度器
 * 管理定时提醒、后台任务、系统级提醒等功能
 */

import { reminderAgentManager } from '@kit.ReminderAgentKit';
import { backgroundTaskManager } from '@kit.BackgroundTasksKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { Contact } from '../../common/types/ContactTypes';
import { AppSettings } from '../../common/types/SettingsTypes';
import { ContactService } from '../data/ContactService';
import { SettingsService } from '../settings/SettingsService';
import { NotificationManager } from './NotificationManager';
import { LogConstants } from '../../common/constants/AppConstants';

/**
 * 提醒类型枚举
 */
export enum ReminderType {
  BIRTHDAY_ALARM = 'birthday_alarm',
  ANNIVERSARY_ALARM = 'anniversary_alarm',
  PREPARATION_REMINDER = 'preparation_reminder',
  WEEKLY_SUMMARY = 'weekly_summary'
}

/**
 * 提醒配置接口
 */
export interface ReminderConfig {
  id: string;
  type: ReminderType;
  title: string;
  content: string;
  triggerTime: Date;
  repeatType?: reminderAgentManager.ReminderType;
  contactId?: string;
  enabled: boolean;
  snoozeCount?: number;
  maxSnoozeCount?: number;
}

export class ReminderScheduler {
  private static instance: ReminderScheduler;
  private contactService = ContactService.getInstance();
  private settingsService = SettingsService.getInstance();
  private notificationManager = NotificationManager.getInstance();
  private activeReminders: Map<string, ReminderConfig> = new Map();
  private backgroundTaskId: number | null = null;

  private constructor() {
    this.initializeScheduler();
  }

  public static getInstance(): ReminderScheduler {
    if (!ReminderScheduler.instance) {
      ReminderScheduler.instance = new ReminderScheduler();
    }
    return ReminderScheduler.instance;
  }

  /**
   * 初始化调度器
   */
  private async initializeScheduler(): Promise<void> {
    try {
      // 请求提醒代理权限
      await this.requestReminderPermissions();
      
      // 启动后台任务
      await this.startBackgroundTask();
      
      // 加载已有的提醒
      await this.loadExistingReminders();
      
      // 开始定期调度
      this.startPeriodicScheduling();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 'ReminderScheduler initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, `Failed to initialize ReminderScheduler: ${error}`);
    }
  }

  /**
   * 请求提醒权限
   */
  private async requestReminderPermissions(): Promise<void> {
    try {
      await reminderAgentManager.requestRelevantPermissions();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 'Reminder permissions granted');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, `Failed to request reminder permissions: ${error}`);
      throw error;
    }
  }

  /**
   * 启动后台任务
   */
  private async startBackgroundTask(): Promise<void> {
    try {
      const request = {
        bgMode: backgroundTaskManager.BackgroundMode.DATA_TRANSFER,
        wantAgent: null // 在实际实现中需要创建WantAgent
      };

      this.backgroundTaskId = await backgroundTaskManager.requestSuspendDelay('birthday_reminder_background', () => {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 'Background task expired');
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 'Background task started');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, `Failed to start background task: ${error}`);
    }
  }

  /**
   * 为联系人创建生日提醒
   */
  async createBirthdayReminder(contact: Contact, advanceDays: number = 1): Promise<string> {
    try {
      const settings = await this.settingsService.getSettings();
      if (!settings.notification.enabled) {
        throw new Error('通知未启用');
      }

      const reminderId = this.generateReminderId(ReminderType.BIRTHDAY_ALARM, contact.id);
      const triggerTime = this.calculateTriggerTime(contact.birthday.date, advanceDays, settings.notification.reminderTime);

      const reminderRequest: reminderAgentManager.ReminderRequestAlarm = {
        reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
        hour: triggerTime.getHours(),
        minute: triggerTime.getMinutes(),
        daysOfWeek: [],
        title: `🎉 ${contact.name} 的生日提醒`,
        content: advanceDays === 0 
          ? `今天是 ${contact.name} 的生日！` 
          : `${contact.name} 的生日还有 ${advanceDays} 天`,
        expiredContent: '提醒已过期',
        notificationId: parseInt(reminderId.replace(/\D/g, ''), 10),
        slotType: reminderAgentManager.SlotType.CONTENT_INFORMATION
      };

      // 如果是年度重复提醒
      if (advanceDays === 0) {
        reminderRequest.repeatMonths = [triggerTime.getMonth() + 1];
        reminderRequest.repeatDays = [triggerTime.getDate()];
      }

      // 发布提醒
      const publishedId = await reminderAgentManager.publishReminder(reminderRequest);

      // 保存提醒配置
      const config: ReminderConfig = {
        id: reminderId,
        type: ReminderType.BIRTHDAY_ALARM,
        title: reminderRequest.title,
        content: reminderRequest.content,
        triggerTime,
        contactId: contact.id,
        enabled: true,
        snoozeCount: 0,
        maxSnoozeCount: 3
      };

      this.activeReminders.set(reminderId, config);
      await this.saveReminderConfig(config);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Birthday reminder created for ${contact.name}, published ID: ${publishedId}`);

      return reminderId;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to create birthday reminder: ${error}`);
      throw error;
    }
  }

  /**
   * 批量创建生日提醒
   */
  async createBatchBirthdayReminders(): Promise<string[]> {
    const contacts = await this.contactService.searchContacts({ pageSize: 1000 });
    const settings = await this.settingsService.getSettings();
    const reminderIds: string[] = [];

    if (!settings.notification.enabled) {
      return reminderIds;
    }

    const advanceDays = settings.notification.advanceDays || [1, 7];

    for (const contact of contacts) {
      if (!contact.birthday.date) continue;

      try {
        // 为每个提前天数创建提醒
        for (const days of advanceDays) {
          const reminderId = await this.createBirthdayReminder(contact, days);
          reminderIds.push(reminderId);
          
          // 避免创建过快
          await this.delay(50);
        }

        // 创建当天提醒
        if (!advanceDays.includes(0)) {
          const reminderId = await this.createBirthdayReminder(contact, 0);
          reminderIds.push(reminderId);
        }

      } catch (error) {
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
          `Failed to create reminder for ${contact.name}: ${error}`);
      }
    }

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
      `Created ${reminderIds.length} birthday reminders`);

    return reminderIds;
  }

  /**
   * 创建准备提醒
   */
  async createPreparationReminder(contact: Contact, reminderTime: Date, message: string): Promise<string> {
    try {
      const reminderId = this.generateReminderId(ReminderType.PREPARATION_REMINDER, contact.id);

      const reminderRequest: reminderAgentManager.ReminderRequestAlarm = {
        reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
        hour: reminderTime.getHours(),
        minute: reminderTime.getMinutes(),
        title: `📝 准备提醒`,
        content: message,
        expiredContent: '准备提醒已过期',
        notificationId: parseInt(reminderId.replace(/\D/g, ''), 10),
        slotType: reminderAgentManager.SlotType.SERVICE_INFORMATION
      };

      const publishedId = await reminderAgentManager.publishReminder(reminderRequest);

      const config: ReminderConfig = {
        id: reminderId,
        type: ReminderType.PREPARATION_REMINDER,
        title: reminderRequest.title,
        content: reminderRequest.content,
        triggerTime: reminderTime,
        contactId: contact.id,
        enabled: true
      };

      this.activeReminders.set(reminderId, config);
      await this.saveReminderConfig(config);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Preparation reminder created, published ID: ${publishedId}`);

      return reminderId;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to create preparation reminder: ${error}`);
      throw error;
    }
  }

  /**
   * 创建周总结提醒
   */
  async createWeeklySummaryReminder(): Promise<string> {
    try {
      const settings = await this.settingsService.getSettings();
      const reminderId = this.generateReminderId(ReminderType.WEEKLY_SUMMARY, 'weekly');

      // 每周日晚上8点提醒
      const reminderRequest: reminderAgentManager.ReminderRequestAlarm = {
        reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
        hour: 20,
        minute: 0,
        daysOfWeek: [0], // 周日
        title: '📊 本周生日总结',
        content: '查看本周的生日提醒和统计信息',
        expiredContent: '周总结提醒已过期',
        notificationId: parseInt(reminderId.replace(/\D/g, ''), 10),
        slotType: reminderAgentManager.SlotType.SERVICE_INFORMATION
      };

      const publishedId = await reminderAgentManager.publishReminder(reminderRequest);

      const config: ReminderConfig = {
        id: reminderId,
        type: ReminderType.WEEKLY_SUMMARY,
        title: reminderRequest.title,
        content: reminderRequest.content,
        triggerTime: new Date(), // 这里只是占位，实际由系统按周重复
        enabled: settings.data.enableWeeklySummary || false
      };

      this.activeReminders.set(reminderId, config);
      await this.saveReminderConfig(config);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Weekly summary reminder created, published ID: ${publishedId}`);

      return reminderId;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to create weekly summary reminder: ${error}`);
      throw error;
    }
  }

  /**
   * 更新提醒配置
   */
  async updateReminder(reminderId: string, updates: Partial<ReminderConfig>): Promise<void> {
    try {
      const existingConfig = this.activeReminders.get(reminderId);
      if (!existingConfig) {
        throw new Error('提醒不存在');
      }

      const updatedConfig = { ...existingConfig, ...updates };

      // 如果更新了时间或启用状态，需要重新发布提醒
      if (updates.triggerTime || updates.enabled !== undefined) {
        await this.cancelReminder(reminderId);
        
        if (updatedConfig.enabled) {
          // 重新创建提醒
          if (updatedConfig.contactId) {
            const contact = await this.contactService.getContact(updatedConfig.contactId);
            if (contact) {
              await this.createBirthdayReminder(contact, 1); // 默认提前1天
            }
          }
        }
      }

      this.activeReminders.set(reminderId, updatedConfig);
      await this.saveReminderConfig(updatedConfig);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Reminder updated: ${reminderId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to update reminder: ${error}`);
      throw error;
    }
  }

  /**
   * 取消提醒
   */
  async cancelReminder(reminderId: string): Promise<void> {
    try {
      const config = this.activeReminders.get(reminderId);
      if (!config) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
          `Reminder not found: ${reminderId}`);
        return;
      }

      const notificationId = parseInt(reminderId.replace(/\D/g, ''), 10);
      await reminderAgentManager.cancelReminder(notificationId);

      this.activeReminders.delete(reminderId);
      await this.removeReminderConfig(reminderId);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Reminder cancelled: ${reminderId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to cancel reminder: ${error}`);
    }
  }

  /**
   * 取消所有提醒
   */
  async cancelAllReminders(): Promise<void> {
    try {
      const reminderIds = Array.from(this.activeReminders.keys());
      
      for (const reminderId of reminderIds) {
        await this.cancelReminder(reminderId);
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 'All reminders cancelled');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to cancel all reminders: ${error}`);
    }
  }

  /**
   * 暂停提醒（贪睡）
   */
  async snoozeReminder(reminderId: string, snoozeMinutes: number = 10): Promise<void> {
    try {
      const config = this.activeReminders.get(reminderId);
      if (!config) {
        throw new Error('提醒不存在');
      }

      if (config.snoozeCount !== undefined && config.maxSnoozeCount !== undefined) {
        if (config.snoozeCount >= config.maxSnoozeCount) {
          hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
            `Max snooze count reached for reminder: ${reminderId}`);
          return;
        }
      }

      // 取消当前提醒
      await this.cancelReminder(reminderId);

      // 创建新的延迟提醒
      const newTriggerTime = new Date(Date.now() + snoozeMinutes * 60 * 1000);
      const snoozeReminderId = `${reminderId}_snooze_${Date.now()}`;

      const reminderRequest: reminderAgentManager.ReminderRequestAlarm = {
        reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
        hour: newTriggerTime.getHours(),
        minute: newTriggerTime.getMinutes(),
        title: `⏰ ${config.title}（延迟提醒）`,
        content: config.content,
        expiredContent: '延迟提醒已过期',
        notificationId: parseInt(snoozeReminderId.replace(/\D/g, ''), 10),
        slotType: reminderAgentManager.SlotType.CONTENT_INFORMATION
      };

      await reminderAgentManager.publishReminder(reminderRequest);

      // 更新配置
      const snoozeConfig: ReminderConfig = {
        ...config,
        id: snoozeReminderId,
        triggerTime: newTriggerTime,
        snoozeCount: (config.snoozeCount || 0) + 1
      };

      this.activeReminders.set(snoozeReminderId, snoozeConfig);
      await this.saveReminderConfig(snoozeConfig);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Reminder snoozed for ${snoozeMinutes} minutes: ${reminderId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to snooze reminder: ${error}`);
      throw error;
    }
  }

  /**
   * 获取所有活动提醒
   */
  getActiveReminders(): ReminderConfig[] {
    return Array.from(this.activeReminders.values());
  }

  /**
   * 获取指定联系人的提醒
   */
  getContactReminders(contactId: string): ReminderConfig[] {
    return Array.from(this.activeReminders.values()).filter(
      config => config.contactId === contactId
    );
  }

  /**
   * 检查提醒状态
   */
  async checkReminderStatus(): Promise<void> {
    try {
      const validReminders = await reminderAgentManager.getValidReminders();
      const activeIds = new Set(this.activeReminders.keys());
      const systemIds = new Set(validReminders.map(r => r.reminderId?.toString() || ''));

      // 清理系统中不存在的提醒
      for (const reminderId of activeIds) {
        const notificationId = parseInt(reminderId.replace(/\D/g, ''), 10);
        if (!systemIds.has(notificationId.toString())) {
          this.activeReminders.delete(reminderId);
          await this.removeReminderConfig(reminderId);
          hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
            `Removed invalid reminder: ${reminderId}`);
        }
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Reminder status checked, active: ${this.activeReminders.size}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to check reminder status: ${error}`);
    }
  }

  // 私有方法

  private async loadExistingReminders(): Promise<void> {
    try {
      const validReminders = await reminderAgentManager.getValidReminders();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Loaded ${validReminders.length} existing reminders`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to load existing reminders: ${error}`);
    }
  }

  private startPeriodicScheduling(): void {
    // 每小时检查一次提醒状态
    setInterval(async () => {
      await this.checkReminderStatus();
    }, 60 * 60 * 1000);

    // 每天凌晨2点重新安排提醒
    this.scheduleDaily(() => {
      this.rescheduleAllReminders();
    }, 2, 0);
  }

  private scheduleDaily(callback: () => void, hour: number, minute: number): void {
    const now = new Date();
    const scheduledTime = new Date();
    scheduledTime.setHours(hour, minute, 0, 0);

    if (scheduledTime <= now) {
      scheduledTime.setDate(scheduledTime.getDate() + 1);
    }

    const msUntilScheduled = scheduledTime.getTime() - now.getTime();

    setTimeout(() => {
      callback();
      // 每24小时重复一次
      setInterval(callback, 24 * 60 * 60 * 1000);
    }, msUntilScheduled);
  }

  private async rescheduleAllReminders(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 'Rescheduling all reminders');
      
      // 重新创建生日提醒
      await this.createBatchBirthdayReminders();
      
      // 重新创建周总结提醒
      await this.createWeeklySummaryReminder();
      
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to reschedule reminders: ${error}`);
    }
  }

  private calculateTriggerTime(birthdayStr: string, advanceDays: number, reminderTime: string): Date {
    const birthday = new Date(birthdayStr);
    const currentYear = new Date().getFullYear();
    
    // 计算今年的生日
    let thisYearBirthday = new Date(currentYear, birthday.getMonth(), birthday.getDate());
    
    // 如果今年的生日已过，则使用明年的生日
    const now = new Date();
    if (thisYearBirthday < now) {
      thisYearBirthday = new Date(currentYear + 1, birthday.getMonth(), birthday.getDate());
    }

    // 减去提前天数
    const triggerDate = new Date(thisYearBirthday);
    triggerDate.setDate(triggerDate.getDate() - advanceDays);

    // 设置提醒时间
    const [hours, minutes] = reminderTime.split(':').map(Number);
    triggerDate.setHours(hours, minutes, 0, 0);

    return triggerDate;
  }

  private generateReminderId(type: ReminderType, suffix: string): string {
    return `${type}_${suffix}_${Date.now()}`;
  }

  private async saveReminderConfig(config: ReminderConfig): Promise<void> {
    // TODO: 实现保存提醒配置到本地存储
    hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
      `Saving reminder config: ${config.id}`);
  }

  private async removeReminderConfig(reminderId: string): Promise<void> {
    // TODO: 实现从本地存储删除提醒配置
    hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
      `Removing reminder config: ${reminderId}`);
  }

  private delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }

  /**
   * 清理资源
   */
  async cleanup(): Promise<void> {
    try {
      // 停止后台任务
      if (this.backgroundTaskId !== null) {
        backgroundTaskManager.cancelSuspendDelay(this.backgroundTaskId);
        this.backgroundTaskId = null;
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 'ReminderScheduler cleanup completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to cleanup ReminderScheduler: ${error}`);
    }
  }
}