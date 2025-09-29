/**
 * 智能通知管理器
 * 提供生日提醒、纪念日通知、智能推送等功能
 */

import { notificationManager } from '@kit.NotificationKit';
import { wantAgent } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { Contact } from '../../common/types/ContactTypes';
import { AppSettings } from '../../common/types/SettingsTypes';
import { ContactService } from '../data/ContactService';
import { SettingsService } from '../settings/SettingsService';
import { LunarCalendarUtil } from '../../utils/LunarCalendarUtil';
import { NotificationConstants, LogConstants } from '../../common/constants/AppConstants';

/**
 * 通知类型枚举
 */
export enum NotificationType {
  BIRTHDAY_TODAY = 'birthday_today',
  BIRTHDAY_TOMORROW = 'birthday_tomorrow',
  BIRTHDAY_WEEK = 'birthday_week',
  ANNIVERSARY_TODAY = 'anniversary_today',
  SYSTEM_REMINDER = 'system_reminder',
  SMART_SUGGESTION = 'smart_suggestion'
}

/**
 * 通知配置接口
 */
export interface NotificationConfig {
  type: NotificationType;
  title: string;
  content: string;
  contact?: Contact;
  actionUrl?: string;
  imageUrl?: string;
  sound?: string;
  vibration?: boolean;
  priority?: number;
}

/**
 * 智能推荐配置
 */
export interface SmartSuggestion {
  id: string;
  type: 'greeting_prepare' | 'gift_suggestion' | 'schedule_reminder';
  title: string;
  content: string;
  contactId?: string;
  data?: any;
  createdAt: string;
  expiresAt: string;
  read: boolean;
}

export class NotificationManager {
  private static instance: NotificationManager;
  private contactService = ContactService.getInstance();
  private settingsService = SettingsService.getInstance();
  private settings: AppSettings | null = null;
  private smartSuggestions: SmartSuggestion[] = [];

  private constructor() {
    this.initializeManager();
  }

  public static getInstance(): NotificationManager {
    if (!NotificationManager.instance) {
      NotificationManager.instance = new NotificationManager();
    }
    return NotificationManager.instance;
  }

  /**
   * 初始化通知管理器
   */
  private async initializeManager(): Promise<void> {
    try {
      // 创建通知渠道
      await this.createNotificationChannels();
      
      // 加载设置
      this.settings = await this.settingsService.getSettings();
      
      // 启动定时检查
      this.startPeriodicCheck();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 'NotificationManager initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, `Failed to initialize NotificationManager: ${error}`);
    }
  }

  /**
   * 创建通知渠道
   */
  private async createNotificationChannels(): Promise<void> {
    try {
      // 生日提醒渠道
      await notificationManager.addSlot({
        type: notificationManager.SlotType.CONTENT_INFORMATION,
        slotId: NotificationConstants.BIRTHDAY_CHANNEL_ID,
        name: NotificationConstants.BIRTHDAY_CHANNEL_NAME,
        description: '生日提醒通知',
        level: notificationManager.SlotLevel.LEVEL_HIGH,
        badgeFlag: true,
        bypassDnd: false,
        lockscreenVisibility: notificationManager.LockScreenVisibility.PUBLIC,
        vibrationEnabled: true,
        sound: 'file://system/etc/notification_sound.ogg',
        lightEnabled: true,
        lightColor: 0xFF0000
      });

      // 纪念日提醒渠道
      await notificationManager.addSlot({
        type: notificationManager.SlotType.CONTENT_INFORMATION,
        slotId: NotificationConstants.ANNIVERSARY_CHANNEL_ID,
        name: NotificationConstants.ANNIVERSARY_CHANNEL_NAME,
        description: '纪念日提醒通知',
        level: notificationManager.SlotLevel.LEVEL_HIGH,
        badgeFlag: true,
        bypassDnd: false,
        lockscreenVisibility: notificationManager.LockScreenVisibility.PUBLIC,
        vibrationEnabled: true,
        sound: 'file://system/etc/notification_sound.ogg'
      });

      // 系统通知渠道
      await notificationManager.addSlot({
        type: notificationManager.SlotType.SERVICE_INFORMATION,
        slotId: NotificationConstants.SYSTEM_CHANNEL_ID,
        name: NotificationConstants.SYSTEM_CHANNEL_NAME,
        description: '系统通知',
        level: notificationManager.SlotLevel.LEVEL_DEFAULT,
        badgeFlag: false,
        bypassDnd: false,
        lockscreenVisibility: notificationManager.LockScreenVisibility.SECRET
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 'Notification channels created');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, `Failed to create notification channels: ${error}`);
    }
  }

  /**
   * 发送生日提醒通知
   */
  async sendBirthdayNotification(contact: Contact, daysUntil: number): Promise<void> {
    if (!this.settings?.notification.enabled || !this.shouldSendNotification()) {
      return;
    }

    try {
      const config = await this.createBirthdayNotificationConfig(contact, daysUntil);
      await this.publishNotification(config);
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Birthday notification sent for ${contact.name}, days until: ${daysUntil}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to send birthday notification: ${error}`);
    }
  }

  /**
   * 创建生日通知配置
   */
  private async createBirthdayNotificationConfig(contact: Contact, daysUntil: number): Promise<NotificationConfig> {
    let type: NotificationType;
    let title: string;
    let content: string;

    if (daysUntil === 0) {
      type = NotificationType.BIRTHDAY_TODAY;
      title = '🎉 今天是生日！';
      content = `今天是 ${contact.name} 的生日，别忘记送上祝福哦！`;
    } else if (daysUntil === 1) {
      type = NotificationType.BIRTHDAY_TOMORROW;
      title = '🗓️ 明天有生日';
      content = `明天是 ${contact.name} 的生日，准备好礼物了吗？`;
    } else {
      type = NotificationType.BIRTHDAY_WEEK;
      title = '📅 即将到来的生日';
      content = `${contact.name} 的生日还有 ${daysUntil} 天，提前准备一下吧！`;
    }

    // 添加农历生日信息
    if (contact.birthday.lunarDate && this.settings?.notification.showLunarDate) {
      const lunarInfo = LunarCalendarUtil.formatLunarDate(contact.birthday.lunarDate);
      content += `（农历 ${lunarInfo}）`;
    }

    return {
      type,
      title,
      content,
      contact,
      actionUrl: `pages/contact/ContactDetailPage?contactId=${contact.id}`,
      sound: NotificationConstants.BIRTHDAY_SOUND,
      vibration: this.settings?.notification.vibration || false,
      priority: notificationManager.SlotLevel.LEVEL_HIGH
    };
  }

  /**
   * 发布通知
   */
  private async publishNotification(config: NotificationConfig): Promise<void> {
    try {
      // 创建WantAgent用于点击处理
      const wantAgentInfo = {
        wants: [
          {
            bundleName: 'com.harmonyos.birthdayreminder',
            abilityName: 'EntryAbility',
            uri: config.actionUrl || ''
          }
        ],
        operationType: wantAgent.OperationType.START_ABILITY,
        requestCode: 0
      };

      const wantAgentObj = await wantAgent.getWantAgent(wantAgentInfo);

      // 构建通知请求
      const notificationRequest: notificationManager.NotificationRequest = {
        id: this.generateNotificationId(config.type),
        slotType: this.getSlotType(config.type),
        content: {
          contentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
          normal: {
            title: config.title,
            text: config.content,
            additionalText: this.getAdditionalText(config)
          }
        },
        wantAgent: wantAgentObj,
        actionButtons: this.createActionButtons(config),
        isOngoing: false,
        isUnremovable: false,
        deliveryTime: new Date().getTime(),
        tapDismissed: true,
        autoDeletedTime: new Date().getTime() + 24 * 60 * 60 * 1000, // 24小时后自动删除
        groupName: this.getGroupName(config.type),
        extraInfo: {
          contactId: config.contact?.id,
          notificationType: config.type
        }
      };

      // 添加大图标（如果有头像）
      if (config.contact?.avatar) {
        notificationRequest.largeIcon = config.contact.avatar;
      }

      // 发布通知
      await notificationManager.publish(notificationRequest);

      // 记录通知历史
      await this.recordNotificationHistory(config);

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to publish notification: ${error}`);
      throw error;
    }
  }

  /**
   * 批量发送生日提醒
   */
  async sendBatchBirthdayNotifications(): Promise<void> {
    if (!this.settings?.notification.enabled) {
      return;
    }

    try {
      const upcomingBirthdays = await this.getUpcomingBirthdays();
      
      for (const item of upcomingBirthdays) {
        await this.sendBirthdayNotification(item.contact, item.daysUntil);
        
        // 避免通知发送过快
        await this.delay(100);
      }

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Sent ${upcomingBirthdays.length} birthday notifications`);
        
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to send batch notifications: ${error}`);
    }
  }

  /**
   * 获取即将到来的生日
   */
  private async getUpcomingBirthdays(): Promise<{contact: Contact, daysUntil: number}[]> {
    const contacts = await this.contactService.searchContacts({ pageSize: 1000 });
    const today = new Date();
    const advanceDays = this.settings?.notification.advanceDays || [1, 3, 7];
    const upcomingBirthdays: {contact: Contact, daysUntil: number}[] = [];

    for (const contact of contacts) {
      if (!contact.birthday.date) continue;

      const daysUntil = this.calculateDaysUntilBirthday(contact.birthday.date, today);
      
      // 检查是否在提醒范围内
      if (daysUntil === 0 || advanceDays.includes(daysUntil)) {
        upcomingBirthdays.push({ contact, daysUntil });
      }
    }

    // 按天数排序
    return upcomingBirthdays.sort((a, b) => a.daysUntil - b.daysUntil);
  }

  /**
   * 计算距离生日的天数
   */
  private calculateDaysUntilBirthday(birthdayStr: string, today: Date): number {
    const birthday = new Date(birthdayStr);
    const thisYear = today.getFullYear();
    const thisYearBirthday = new Date(thisYear, birthday.getMonth(), birthday.getDate());
    
    let targetDate = thisYearBirthday;
    if (thisYearBirthday < today) {
      targetDate = new Date(thisYear + 1, birthday.getMonth(), birthday.getDate());
    }

    const diffTime = targetDate.getTime() - today.getTime();
    return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
  }

  /**
   * 生成智能推荐
   */
  async generateSmartSuggestions(): Promise<SmartSuggestion[]> {
    const suggestions: SmartSuggestion[] = [];

    try {
      // 祝福语准备建议
      const greetingSuggestions = await this.generateGreetingSuggestions();
      suggestions.push(...greetingSuggestions);

      // 礼物建议
      const giftSuggestions = await this.generateGiftSuggestions();
      suggestions.push(...giftSuggestions);

      // 日程提醒建议
      const scheduleSuggestions = await this.generateScheduleSuggestions();
      suggestions.push(...scheduleSuggestions);

      // 保存建议
      this.smartSuggestions = suggestions;

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Generated ${suggestions.length} smart suggestions`);

      return suggestions;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to generate smart suggestions: ${error}`);
      return [];
    }
  }

  /**
   * 生成祝福语准备建议
   */
  private async generateGreetingSuggestions(): Promise<SmartSuggestion[]> {
    const suggestions: SmartSuggestion[] = [];
    const upcomingBirthdays = await this.getUpcomingBirthdays();

    for (const item of upcomingBirthdays) {
      if (item.daysUntil <= 3) {
        suggestions.push({
          id: `greeting_${item.contact.id}_${Date.now()}`,
          type: 'greeting_prepare',
          title: '💬 准备祝福语',
          content: `为 ${item.contact.name} 准备个性化生日祝福语`,
          contactId: item.contact.id,
          data: { daysUntil: item.daysUntil },
          createdAt: new Date().toISOString(),
          expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString(),
          read: false
        });
      }
    }

    return suggestions;
  }

  /**
   * 生成礼物建议
   */
  private async generateGiftSuggestions(): Promise<SmartSuggestion[]> {
    const suggestions: SmartSuggestion[] = [];
    const upcomingBirthdays = await this.getUpcomingBirthdays();

    for (const item of upcomingBirthdays) {
      if (item.daysUntil <= 7 && item.daysUntil > 0) {
        const giftIdeas = this.getGiftIdeasByRelation(item.contact.relation);
        
        suggestions.push({
          id: `gift_${item.contact.id}_${Date.now()}`,
          type: 'gift_suggestion',
          title: '🎁 礼物建议',
          content: `为 ${item.contact.name} 推荐合适的生日礼物`,
          contactId: item.contact.id,
          data: { 
            daysUntil: item.daysUntil,
            giftIdeas: giftIdeas,
            relation: item.contact.relation 
          },
          createdAt: new Date().toISOString(),
          expiresAt: new Date(Date.now() + 7 * 24 * 60 * 60 * 1000).toISOString(),
          read: false
        });
      }
    }

    return suggestions;
  }

  /**
   * 生成日程提醒建议
   */
  private async generateScheduleSuggestions(): Promise<SmartSuggestion[]> {
    const suggestions: SmartSuggestion[] = [];
    const upcomingBirthdays = await this.getUpcomingBirthdays();

    for (const item of upcomingBirthdays) {
      if (item.daysUntil === 1) {
        suggestions.push({
          id: `schedule_${item.contact.id}_${Date.now()}`,
          type: 'schedule_reminder',
          title: '📅 设置日程提醒',
          content: `明天是 ${item.contact.name} 的生日，要设置日程提醒吗？`,
          contactId: item.contact.id,
          data: { 
            daysUntil: item.daysUntil,
            birthDate: item.contact.birthday.date 
          },
          createdAt: new Date().toISOString(),
          expiresAt: new Date(Date.now() + 2 * 24 * 60 * 60 * 1000).toISOString(),
          read: false
        });
      }
    }

    return suggestions;
  }

  /**
   * 根据关系获取礼物建议
   */
  private getGiftIdeasByRelation(relation?: string): string[] {
    const giftMap: Record<string, string[]> = {
      '家人': ['保健品', '家居用品', '电子产品', '服饰', '美食'],
      '朋友': ['书籍', '数码配件', '美妆用品', '运动用品', '文创产品'],
      '同事': ['办公用品', '茶叶咖啡', '小装饰品', '书籍', '植物'],
      '恋人': ['首饰', '香水', '鲜花', '情侣用品', '浪漫礼品'],
      '同学': ['书籍', '文具', '数码产品', '运动用品', '纪念品'],
      '长辈': ['保健品', '茶叶', '传统工艺品', '舒适用品', '营养品']
    };

    return giftMap[relation || '朋友'] || giftMap['朋友'];
  }

  /**
   * 启动定期检查
   */
  private startPeriodicCheck(): void {
    // 每小时检查一次
    setInterval(async () => {
      if (this.shouldPerformPeriodicCheck()) {
        await this.performPeriodicTasks();
      }
    }, 60 * 60 * 1000);

    // 每天上午9点发送生日提醒
    this.scheduleDailyReminder();
  }

  /**
   * 安排每日提醒
   */
  private scheduleDailyReminder(): void {
    const now = new Date();
    const tomorrow = new Date(now);
    tomorrow.setDate(tomorrow.getDate() + 1);
    tomorrow.setHours(9, 0, 0, 0);

    const msUntilTomorrow = tomorrow.getTime() - now.getTime();

    setTimeout(async () => {
      await this.sendBatchBirthdayNotifications();
      await this.generateSmartSuggestions();
      
      // 每24小时重复一次
      setInterval(async () => {
        await this.sendBatchBirthdayNotifications();
        await this.generateSmartSuggestions();
      }, 24 * 60 * 60 * 1000);
      
    }, msUntilTomorrow);
  }

  /**
   * 执行定期任务
   */
  private async performPeriodicTasks(): Promise<void> {
    try {
      // 清理过期的智能建议
      this.cleanExpiredSuggestions();
      
      // 生成新的智能建议
      await this.generateSmartSuggestions();
      
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to perform periodic tasks: ${error}`);
    }
  }

  /**
   * 清理过期建议
   */
  private cleanExpiredSuggestions(): void {
    const now = new Date().getTime();
    this.smartSuggestions = this.smartSuggestions.filter(suggestion => {
      return new Date(suggestion.expiresAt).getTime() > now;
    });
  }

  /**
   * 获取智能建议
   */
  getSmartSuggestions(): SmartSuggestion[] {
    return this.smartSuggestions.filter(s => !s.read);
  }

  /**
   * 标记建议为已读
   */
  markSuggestionAsRead(suggestionId: string): void {
    const suggestion = this.smartSuggestions.find(s => s.id === suggestionId);
    if (suggestion) {
      suggestion.read = true;
    }
  }

  /**
   * 取消通知
   */
  async cancelNotification(notificationId: number): Promise<void> {
    try {
      await notificationManager.cancel(notificationId);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Notification cancelled: ${notificationId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to cancel notification: ${error}`);
    }
  }

  /**
   * 取消所有通知
   */
  async cancelAllNotifications(): Promise<void> {
    try {
      await notificationManager.cancelAll();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 'All notifications cancelled');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
        `Failed to cancel all notifications: ${error}`);
    }
  }

  // 辅助方法

  private shouldSendNotification(): boolean {
    if (!this.settings?.notification.enabled) return false;
    
    const now = new Date();
    const currentTime = `${now.getHours().toString().padStart(2, '0')}:${now.getMinutes().toString().padStart(2, '0')}`;
    
    // 检查静默时间
    const quietStart = this.settings.notification.quietTimeStart || NotificationConstants.DEFAULT_QUIET_START;
    const quietEnd = this.settings.notification.quietTimeEnd || NotificationConstants.DEFAULT_QUIET_END;
    
    if (this.isInQuietTime(currentTime, quietStart, quietEnd)) {
      return false;
    }
    
    return true;
  }

  private shouldPerformPeriodicCheck(): boolean {
    const now = new Date();
    const hour = now.getHours();
    
    // 在凌晨1-6点不执行定期检查
    return hour < 1 || hour >= 6;
  }

  private isInQuietTime(currentTime: string, quietStart: string, quietEnd: string): boolean {
    const current = this.timeToMinutes(currentTime);
    const start = this.timeToMinutes(quietStart);
    const end = this.timeToMinutes(quietEnd);
    
    if (start <= end) {
      return current >= start && current <= end;
    } else {
      // 跨天的情况
      return current >= start || current <= end;
    }
  }

  private timeToMinutes(time: string): number {
    const [hours, minutes] = time.split(':').map(Number);
    return hours * 60 + minutes;
  }

  private generateNotificationId(type: NotificationType): number {
    const baseId = {
      [NotificationType.BIRTHDAY_TODAY]: NotificationConstants.BIRTHDAY_NOTIFICATION_ID,
      [NotificationType.BIRTHDAY_TOMORROW]: NotificationConstants.BIRTHDAY_NOTIFICATION_ID + 1,
      [NotificationType.BIRTHDAY_WEEK]: NotificationConstants.BIRTHDAY_NOTIFICATION_ID + 2,
      [NotificationType.ANNIVERSARY_TODAY]: NotificationConstants.ANNIVERSARY_NOTIFICATION_ID,
      [NotificationType.SYSTEM_REMINDER]: NotificationConstants.REMINDER_NOTIFICATION_ID,
      [NotificationType.SMART_SUGGESTION]: NotificationConstants.REMINDER_NOTIFICATION_ID + 1
    };
    
    return baseId[type] || NotificationConstants.REMINDER_NOTIFICATION_ID;
  }

  private getSlotType(type: NotificationType): notificationManager.SlotType {
    switch (type) {
      case NotificationType.BIRTHDAY_TODAY:
      case NotificationType.BIRTHDAY_TOMORROW:
      case NotificationType.BIRTHDAY_WEEK:
        return notificationManager.SlotType.CONTENT_INFORMATION;
      case NotificationType.ANNIVERSARY_TODAY:
        return notificationManager.SlotType.CONTENT_INFORMATION;
      case NotificationType.SYSTEM_REMINDER:
      case NotificationType.SMART_SUGGESTION:
        return notificationManager.SlotType.SERVICE_INFORMATION;
      default:
        return notificationManager.SlotType.CONTENT_INFORMATION;
    }
  }

  private getAdditionalText(config: NotificationConfig): string {
    if (config.contact?.relation) {
      return config.contact.relation;
    }
    return '';
  }

  private getGroupName(type: NotificationType): string {
    if (type.includes('birthday')) {
      return 'birthday_reminders';
    } else if (type.includes('anniversary')) {
      return 'anniversary_reminders';
    } else {
      return 'system_notifications';
    }
  }

  private createActionButtons(config: NotificationConfig): notificationManager.NotificationActionButton[] {
    const buttons: notificationManager.NotificationActionButton[] = [];

    if (config.contact) {
      buttons.push({
        title: '查看详情',
        wantAgent: null // 在实际实现中需要创建对应的WantAgent
      });

      if (config.type.includes('birthday')) {
        buttons.push({
          title: '生成祝福',
          wantAgent: null
        });
      }
    }

    return buttons;
  }

  private async recordNotificationHistory(config: NotificationConfig): Promise<void> {
    // TODO: 实现通知历史记录功能
    hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_NOTIFICATION, 
      `Recording notification history: ${config.type}`);
  }

  private delay(ms: number): Promise<void> {
    return new Promise(resolve => setTimeout(resolve, ms));
  }
}