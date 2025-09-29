/**
 * 通知提醒服务
 * 支持多种提醒方式：本地通知、震动、铃声、弹窗等
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { promptAction } from '@kit.ArkUI';
import { reminderAgentManager } from '@kit.BackgroundTasksKit';
import { common } from '@kit.AbilityKit';
import { Contact } from '../../common/types/ContactTypes';
import { RelationType, Gender } from '../../common/types/CommonTypes';
import { LogConstants } from '../../common/constants/AppConstants';
import { TimedReminderService, ReminderType } from './TimedReminderService';

// 通知设置接口
interface NotificationSettings {
  enabled: boolean;
  soundEnabled: boolean;
  vibrationEnabled: boolean;
  notificationEnabled: boolean;
  dialogEnabled: boolean;
  badgeEnabled: boolean;
  reminderTime: string;
  advanceRemindDays: number;
  selectedRingtone: string;
  repeatDaily: boolean;
  weekendEnabled: boolean;
}

/**
 * 通知提醒服务类
 */
export class NotificationService {
  private static instance: NotificationService;
  private timedReminderService: TimedReminderService = TimedReminderService.getInstance();
  private context?: common.UIAbilityContext;
  private settings: NotificationSettings = {
    enabled: true,
    soundEnabled: true,
    vibrationEnabled: true,
    notificationEnabled: true,
    dialogEnabled: true,
    badgeEnabled: true,
    reminderTime: '09:00',
    advanceRemindDays: 1,
    selectedRingtone: '默认铃声',
    repeatDaily: true,
    weekendEnabled: true
  };

  private constructor() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Service initialized');
  }

  /**
   * 获取单例实例
   */
  public static getInstance(): NotificationService {
    if (!NotificationService.instance) {
      NotificationService.instance = new NotificationService();
    }
    return NotificationService.instance;
  }

  /**
   * 设置上下文，用于权限检查
   */
  public setContext(context: common.UIAbilityContext): void {
    this.context = context;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Context set for permission checks');
  }

  /**
   * 获取当前通知设置
   */
  public getSettings(): NotificationSettings {
    return {
      enabled: this.settings.enabled,
      soundEnabled: this.settings.soundEnabled,
      vibrationEnabled: this.settings.vibrationEnabled,
      notificationEnabled: this.settings.notificationEnabled,
      dialogEnabled: this.settings.dialogEnabled,
      badgeEnabled: this.settings.badgeEnabled,
      reminderTime: this.settings.reminderTime,
      advanceRemindDays: this.settings.advanceRemindDays,
      selectedRingtone: this.settings.selectedRingtone,
      repeatDaily: this.settings.repeatDaily,
      weekendEnabled: this.settings.weekendEnabled
    };
  }

  /**
   * 更新通知设置
   */
  public updateSettings(newSettings: Partial<NotificationSettings>): void {
    if (newSettings.enabled !== undefined) this.settings.enabled = newSettings.enabled;
    if (newSettings.soundEnabled !== undefined) this.settings.soundEnabled = newSettings.soundEnabled;
    if (newSettings.vibrationEnabled !== undefined) this.settings.vibrationEnabled = newSettings.vibrationEnabled;
    if (newSettings.notificationEnabled !== undefined) this.settings.notificationEnabled = newSettings.notificationEnabled;
    if (newSettings.dialogEnabled !== undefined) this.settings.dialogEnabled = newSettings.dialogEnabled;
    if (newSettings.badgeEnabled !== undefined) this.settings.badgeEnabled = newSettings.badgeEnabled;
    if (newSettings.reminderTime !== undefined) this.settings.reminderTime = newSettings.reminderTime;
    if (newSettings.advanceRemindDays !== undefined) this.settings.advanceRemindDays = newSettings.advanceRemindDays;
    if (newSettings.selectedRingtone !== undefined) this.settings.selectedRingtone = newSettings.selectedRingtone;
    if (newSettings.repeatDaily !== undefined) this.settings.repeatDaily = newSettings.repeatDaily;
    if (newSettings.weekendEnabled !== undefined) this.settings.weekendEnabled = newSettings.weekendEnabled;

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Settings updated: ${JSON.stringify(newSettings)}`);
  }

  /**
   * 检查通知权限状态
   */
  public async checkPermissionStatus(): Promise<boolean> {
    try {
      // 模拟权限检查
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Checking notification permission...');
      return true; // 简化实现，返回true
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Failed to check permission: ${error}`);
      return false;
    }
  }

  /**
   * 请求通知权限
   */
  public async requestPermission(): Promise<boolean> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Requesting notification permission...');

      // 模拟权限请求
      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Failed to request permission: ${error}`);
      return false;
    }
  }

  /**
   * 发送生日提醒通知
   */
  public async sendBirthdayNotification(contacts: Contact[]): Promise<void> {
    if (!this.settings.enabled || !this.settings.notificationEnabled) {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Birthday notifications are disabled');
      return;
    }

    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Sending birthday notifications for ${contacts.length} contacts`);

      for (const contact of contacts) {
        await this.sendSingleNotification(contact);
      }

      // 触发其他提醒方式
      if (this.settings.vibrationEnabled) {
        await this.triggerVibration();
      }

      if (this.settings.soundEnabled) {
        await this.playNotificationSound();
      }

      if (this.settings.dialogEnabled) {
        this.showBirthdayDialog(contacts);
      }

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Failed to send birthday notifications: ${error}`);
    }
  }

  /**
   * 发送即将到来的生日通知
   */
  public async sendUpcomingBirthdayNotification(contacts: Contact[], days: number): Promise<void> {
    if (!this.settings.enabled || !this.settings.notificationEnabled) {
      return;
    }

    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Sending upcoming birthday notifications for ${contacts.length} contacts in ${days} days`);

      const title = `即将到来的生日提醒`;
      const content = `${days}天后有${contacts.length}个朋友过生日：${contacts.map(c => c.name).join('、')}`;

      promptAction.showToast({
        message: content,
        duration: 3000
      });

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Failed to send upcoming birthday notifications: ${error}`);
    }
  }

  /**
   * 设置定时提醒
   */
  public async scheduleReminderAlarm(hour: number, minute: number): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Scheduling daily reminder at ${hour}:${minute}`);

      // 检查提醒权限
      const hasPermission = await this.timedReminderService.checkReminderPermission(this.context);
      if (!hasPermission) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Reminder permission not granted');
        promptAction.showToast({
          message: '❌ 提醒权限未授予，无法设置定时提醒',
          duration: 3000
        });
        return;
      }

      // 创建真正的系统级定时提醒
      const success = await this.timedReminderService.createDailyCheckReminder(hour, minute);

      if (success) {
        promptAction.showToast({
          message: `✅ 定时提醒已设置在每日${hour.toString().padStart(2, '0')}:${minute.toString().padStart(2, '0')}`,
          duration: 2000
        });
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Daily reminder scheduled successfully');
      } else {
        promptAction.showToast({
          message: '❌ 定时提醒设置失败，请检查权限',
          duration: 2000
        });
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Failed to schedule daily reminder');
      }

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Failed to schedule reminder: ${error}`);
      promptAction.showToast({
        message: '设置定时提醒时发生错误',
        duration: 2000
      });
    }
  }

  /**
   * 取消所有提醒
   */
  public async cancelAllReminders(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Cancelling all reminders');

      // 取消所有系统级定时提醒
      const cancelledCount = await this.timedReminderService.cancelAllReminders();

      promptAction.showToast({
        message: `已取消${cancelledCount}个定时提醒`,
        duration: 2000
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Cancelled ${cancelledCount} reminders`);

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Failed to cancel reminders: ${error}`);
      promptAction.showToast({
        message: '取消提醒时发生错误',
        duration: 2000
      });
    }
  }

  /**
   * 为特定生日创建定时提醒
   */
  public async scheduleBirthdayReminder(contact: Contact, reminderDate: Date, reminderTime: string): Promise<boolean> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[NotificationService] Scheduling birthday reminder for ${contact.name} at ${reminderTime}`);

      // 解析提醒时间
      const timeParts = reminderTime.split(':');
      const hour = parseInt(timeParts[0]);
      const minute = parseInt(timeParts[1]);

      // 设置完整的提醒时间
      const triggerTime = new Date(reminderDate);
      triggerTime.setHours(hour, minute, 0, 0);

      // 如果时间已经过了，不创建提醒
      if (triggerTime <= new Date()) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[NotificationService] Trigger time has passed: ${triggerTime}`);
        return false;
      }

      // 检查提醒权限
      const hasPermission = await this.timedReminderService.checkReminderPermission(this.context);
      if (!hasPermission) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Reminder permission not granted');
        return false;
      }

      // 创建生日提醒
      const success = await this.timedReminderService.createBirthdayReminder(contact, triggerTime);

      if (success) {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[NotificationService] Birthday reminder scheduled for ${contact.name}`);
      } else {
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[NotificationService] Failed to schedule birthday reminder for ${contact.name}`);
      }

      return success;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[NotificationService] Failed to schedule birthday reminder: ${error}`);
      return false;
    }
  }

  /**
   * 为即将到来的生日创建提前提醒
   */
  public async scheduleUpcomingBirthdayReminder(contacts: Contact[], days: number, reminderTime: string): Promise<boolean> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[NotificationService] Scheduling upcoming birthday reminder for ${contacts.length} contacts in ${days} days`);

      // 解析提醒时间
      const timeParts = reminderTime.split(':');
      const hour = parseInt(timeParts[0]);
      const minute = parseInt(timeParts[1]);

      // 计算提醒日期（今天减去提前天数）
      const triggerTime = new Date();
      triggerTime.setDate(triggerTime.getDate() - days);
      triggerTime.setHours(hour, minute, 0, 0);

      // 如果时间已经过了，设置为明天
      if (triggerTime <= new Date()) {
        triggerTime.setDate(triggerTime.getDate() + 1);
      }

      // 检查提醒权限
      const hasPermission = await this.timedReminderService.checkReminderPermission(this.context);
      if (!hasPermission) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Reminder permission not granted');
        return false;
      }

      // 创建即将到来的生日提醒
      const success = await this.timedReminderService.createUpcomingBirthdayReminder(contacts, days, triggerTime);

      if (success) {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[NotificationService] Upcoming birthday reminder scheduled for ${contacts.length} contacts`);
      } else {
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[NotificationService] Failed to schedule upcoming birthday reminder`);
      }

      return success;

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[NotificationService] Failed to schedule upcoming birthday reminder: ${error}`);
      return false;
    }
  }

  /**
   * 获取当前活跃的提醒列表
   */
  public async getActiveReminders(): Promise<reminderAgentManager.ReminderRequest[]> {
    try {
      return await this.timedReminderService.getActiveReminders();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[NotificationService] Failed to get active reminders: ${error}`);
      return [];
    }
  }

  /**
   * 测试通知功能
   */
  public async testNotification(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Testing notification...');

      promptAction.showToast({
        message: '🎂 测试通知：这是一个生日提醒测试！',
        duration: 3000
      });

      if (this.settings.vibrationEnabled) {
        await this.triggerVibration();
      }

      if (this.settings.soundEnabled) {
        await this.playNotificationSound();
      }

    } catch (error) {
      const errorMessage = `[NotificationService] Failed to test notification: ${error}`;
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, errorMessage);
      throw new Error(errorMessage);
    }
  }

  /**
   * 发送单个通知
   */
  private async sendSingleNotification(contact: Contact): Promise<void> {
    try {
      const title = '🎂 生日提醒';
      const content = `今天是${contact.name}的生日，记得送上祝福哦！`;

      promptAction.showToast({
        message: content,
        duration: 3000
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Sent notification for ${contact.name}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Failed to send notification for ${contact.name}: ${error}`);
    }
  }

  /**
   * 触发震动
   */
  private async triggerVibration(): Promise<void> {
    try {
      if (!this.settings.vibrationEnabled) {
        return;
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationService] Triggering vibration...');

      // 简化的震动实现
      promptAction.showToast({
        message: '📳 震动提醒',
        duration: 1000
      });

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Failed to trigger vibration: ${error}`);
    }
  }

  /**
   * 播放通知声音
   */
  private async playNotificationSound(): Promise<void> {
    try {
      if (!this.settings.soundEnabled) {
        return;
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Playing notification sound: ${this.settings.selectedRingtone}`);

      // 简化的声音播放实现
      promptAction.showToast({
        message: `🔊 播放铃声：${this.settings.selectedRingtone}`,
        duration: 1000
      });

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Failed to play sound: ${error}`);
    }
  }

  /**
   * 显示生日弹窗
   */
  private showBirthdayDialog(contacts: Contact[]): void {
    try {
      if (!this.settings.dialogEnabled) {
        return;
      }

      const names = contacts.map(c => c.name).join('、');
      const message = `今天是${names}的生日！\n\n记得送上温馨的祝福哦 🎂`;

      promptAction.showDialog({
        title: '🎉 生日提醒',
        message: message,
        buttons: [
          {
            text: '稍后提醒',
            color: '#666666'
          },
          {
            text: '知道了',
            color: '#4ECDC4'
          }
        ]
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Showed birthday dialog for ${contacts.length} contacts`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `[NotificationService] Failed to show birthday dialog: ${error}`);
    }
  }
}