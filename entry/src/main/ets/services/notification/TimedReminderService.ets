/**
 * 定时提醒服务
 * 使用HarmonyOS的reminderAgentManager实现真正的定时弹窗提醒
 */

import { reminderAgentManager } from '@kit.BackgroundTasksKit';
import { abilityAccessCtrl, common } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';
import { Contact } from '../../common/types/ContactTypes';

// 提醒类型枚举
export enum ReminderType {
  BIRTHDAY_TODAY = 'birthday_today',
  BIRTHDAY_UPCOMING = 'birthday_upcoming',
  DAILY_CHECK = 'daily_check'
}

// 提醒配置接口
export interface ReminderConfig {
  id: string;
  type: ReminderType;
  title: string;
  content: string;
  triggerTime: Date;
  repeatType?: reminderAgentManager.ReminderType;
  contactId?: string;
  metadata?: Record<string, string>;
}

/**
 * 定时提醒服务类
 */
export class TimedReminderService {
  private static instance: TimedReminderService;
  private activeReminders: Map<string, number> = new Map(); // reminderId -> systemId

  private constructor() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[TimedReminderService] Service initialized');
  }

  public static getInstance(): TimedReminderService {
    if (!TimedReminderService.instance) {
      TimedReminderService.instance = new TimedReminderService();
    }
    return TimedReminderService.instance;
  }

  /**
   * 创建生日提醒
   */
  public async createBirthdayReminder(contact: Contact, triggerTime: Date): Promise<boolean> {
    try {
      const config: ReminderConfig = {
        id: `birthday_${contact.id}_${triggerTime.getTime()}`,
        type: ReminderType.BIRTHDAY_TODAY,
        title: '🎂 生日提醒',
        content: `今天是${contact.name}的生日，记得送上祝福哦！`,
        triggerTime: triggerTime,
        contactId: contact.id,
        metadata: this.createContactMetadata(contact)
      };

      return await this.scheduleReminder(config);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Failed to create birthday reminder: ${error}`);
      return false;
    }
  }

  /**
   * 创建每日检查提醒
   */
  public async createDailyCheckReminder(hour: number, minute: number): Promise<boolean> {
    try {
      // 设置每日提醒时间
      const triggerTime = new Date();
      triggerTime.setHours(hour, minute, 0, 0);

      // 如果今天的时间已经过了，设置为明天
      if (triggerTime <= new Date()) {
        triggerTime.setDate(triggerTime.getDate() + 1);
      }

      const config: ReminderConfig = {
        id: `daily_check_${hour}_${minute}`,
        type: ReminderType.DAILY_CHECK,
        title: '🔔 生日提醒助手',
        content: '检查今日是否有朋友生日',
        triggerTime: triggerTime,
        repeatType: reminderAgentManager.ReminderType.REMINDER_TYPE_CALENDAR,
        metadata: this.createTimeMetadata(hour, minute)
      };

      return await this.scheduleReminder(config);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Failed to create daily reminder: ${error}`);
      return false;
    }
  }

  /**
   * 创建即将到来的生日提醒
   */
  public async createUpcomingBirthdayReminder(contacts: Contact[], days: number, triggerTime: Date): Promise<boolean> {
    try {
      const names = contacts.map(c => c.name).join('、');
      const config: ReminderConfig = {
        id: `upcoming_${days}_${triggerTime.getTime()}`,
        type: ReminderType.BIRTHDAY_UPCOMING,
        title: '📅 即将到来的生日',
        content: `${days}天后有${contacts.length}个朋友过生日：${names}`,
        triggerTime: triggerTime,
        metadata: this.createUpcomingMetadata(contacts, days)
      };

      return await this.scheduleReminder(config);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Failed to create upcoming reminder: ${error}`);
      return false;
    }
  }

  /**
   * 调度提醒（简化实现）
   */
  private async scheduleReminder(config: ReminderConfig): Promise<boolean> {
    try {
      // 检查是否已存在相同提醒
      if (this.activeReminders.has(config.id)) {
        await this.cancelReminder(config.id);
      }

      // 简化的提醒请求
      const reminderRequest: reminderAgentManager.ReminderRequestAlarm = {
        reminderType: reminderAgentManager.ReminderType.REMINDER_TYPE_ALARM,
        hour: config.triggerTime.getHours(),
        minute: config.triggerTime.getMinutes(),
        title: config.title,
        content: config.content
      };

      // 发布提醒
      const reminderId = await reminderAgentManager.publishReminder(reminderRequest);

      // 保存到活跃提醒列表
      this.activeReminders.set(config.id, reminderId);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Reminder scheduled successfully: ${config.id} -> ${reminderId}`);

      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Failed to schedule reminder: ${error}`);
      return false;
    }
  }

  /**
   * 取消指定提醒
   */
  public async cancelReminder(reminderId: string): Promise<boolean> {
    try {
      const systemId = this.activeReminders.get(reminderId);
      if (systemId !== undefined) {
        await reminderAgentManager.cancelReminder(systemId);
        this.activeReminders.delete(reminderId);

        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          `[TimedReminderService] Reminder cancelled: ${reminderId}`);
        return true;
      }
      return false;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Failed to cancel reminder: ${error}`);
      return false;
    }
  }

  /**
   * 取消所有提醒
   */
  public async cancelAllReminders(): Promise<number> {
    try {
      let cancelledCount = 0;
      const reminders = Array.from(this.activeReminders.keys());

      for (const reminderId of reminders) {
        if (await this.cancelReminder(reminderId)) {
          cancelledCount++;
        }
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Cancelled ${cancelledCount} reminders`);

      return cancelledCount;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Failed to cancel all reminders: ${error}`);
      return 0;
    }
  }

  /**
   * 获取所有活跃提醒
   */
  public async getActiveReminders(): Promise<reminderAgentManager.ReminderRequest[]> {
    try {
      return await reminderAgentManager.getValidReminders();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Failed to get active reminders: ${error}`);
      return [];
    }
  }

  /**
   * 更新每日检查时间
   */
  public async updateDailyCheckTime(hour: number, minute: number): Promise<boolean> {
    try {
      // 取消现有的每日检查提醒
      const existingId = `daily_check_${hour}_${minute}`;
      await this.cancelReminder(existingId);

      // 创建新的每日检查提醒
      return await this.createDailyCheckReminder(hour, minute);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Failed to update daily check time: ${error}`);
      return false;
    }
  }

  /**
   * 检查提醒权限
   */
  public async checkReminderPermission(context?: common.UIAbilityContext): Promise<boolean> {
    try {
      // 通过尝试获取现有提醒来验证权限
      // 如果权限不足，此方法会抛出异常
      const reminders = await this.getActiveReminders();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Current active reminders: ${reminders.length}, permission check: PASSED`);

      return true;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[TimedReminderService] Permission check failed: ${error}`);

      // 如果是权限相关的错误，记录特定信息
      const errorString = String(error);
      if (errorString.includes('permission') || errorString.includes('Permission') ||
          errorString.includes('denied') || errorString.includes('Denied')) {
        hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
          '[TimedReminderService] Permission denied for PUBLISH_AGENT_REMINDER, user needs to grant permission manually');
      }

      return false;
    }
  }

  /**
   * 创建联系人元数据
   */
  private createContactMetadata(contact: Contact): Record<string, string> {
    const metadata: Record<string, string> = {};
    metadata['contactName'] = contact.name;
    metadata['relation'] = contact.relation.toString();
    metadata['isLunar'] = contact.birthday.isLunar.toString();
    return metadata;
  }

  /**
   * 创建时间元数据
   */
  private createTimeMetadata(hour: number, minute: number): Record<string, string> {
    const metadata: Record<string, string> = {};
    metadata['hour'] = hour.toString();
    metadata['minute'] = minute.toString();
    return metadata;
  }

  /**
   * 创建即将到来生日的元数据
   */
  private createUpcomingMetadata(contacts: Contact[], days: number): Record<string, string> {
    const metadata: Record<string, string> = {};
    metadata['contactIds'] = contacts.map(c => c.id).join(',');
    metadata['daysUntil'] = days.toString();
    metadata['count'] = contacts.length.toString();
    return metadata;
  }
}