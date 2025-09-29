/**
 * 通知中心管理服务
 * 负责通知的创建、存储、分组和管理
 */

import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../../common/constants/AppConstants';
import {
  NotificationItem,
  NotificationType,
  NotificationPriority,
  NotificationStatus,
  NotificationGroup,
  NotificationStats,
  NotificationFilter,
  NotificationSearchResult,
  NotificationCenterConfig,
  NotificationAction,
  NotificationCreationParams
} from '../../common/types/NotificationTypes';
import { Contact } from '../../common/types/ContactTypes';

export class NotificationCenterService {
  private static instance: NotificationCenterService;
  private notifications: NotificationItem[] = [];
  private config: NotificationCenterConfig = {
    maxNotifications: 100,
    autoDeleteAfterDays: 30,
    groupByType: true,
    showTimestamp: true,
    enableSound: true,
    enableVibration: true,
    enableAutoMarkAsRead: false
  };

  private constructor() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[NotificationCenterService] Service initialized');
    this.initializeTestData();
  }

  public static getInstance(): NotificationCenterService {
    if (!NotificationCenterService.instance) {
      NotificationCenterService.instance = new NotificationCenterService();
    }
    return NotificationCenterService.instance;
  }

  /**
   * 创建新通知
   */
  public createNotification(params: NotificationCreationParams): NotificationItem {
    const notification: NotificationItem = {
      id: this.generateId(),
      type: params.type,
      title: params.title,
      content: params.content,
      priority: params.priority || NotificationPriority.NORMAL,
      status: NotificationStatus.UNREAD,
      timestamp: new Date().toISOString(),
      relatedContactId: params.relatedContactId,
      actionUrl: params.actionUrl,
      metadata: params.metadata,
      icon: this.getTypeIcon(params.type),
      iconColor: this.getTypeColor(params.type),
      actions: params.actions || []
    };

    this.notifications.unshift(notification);
    this.cleanupOldNotifications();

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[NotificationCenterService] Created notification: ${notification.title}`);

    return notification;
  }

  /**
   * 创建生日提醒通知
   */
  public createBirthdayNotification(contact: Contact): NotificationItem {
    return this.createNotification({
      type: NotificationType.BIRTHDAY,
      title: '🎂 生日提醒',
      content: `今天是${contact.name}的生日，记得送上祝福哦！`,
      priority: NotificationPriority.HIGH,
      relatedContactId: contact.id,
      metadata: this.createContactMetadata(contact),
      actions: [
        {
          id: 'send_greeting',
          label: '发送祝福',
          icon: '💝',
          style: 'primary' as 'primary' | 'secondary' | 'danger',
          action: () => this.handleSendGreeting(contact.id)
        } as NotificationAction,
        {
          id: 'dismiss',
          label: '稍后提醒',
          icon: '⏰',
          style: 'secondary' as 'primary' | 'secondary' | 'danger',
          action: () => this.handleDismissNotification()
        } as NotificationAction
      ] as NotificationAction[]
    });
  }

  /**
   * 创建即将到来的生日通知
   */
  public createUpcomingBirthdayNotification(contacts: Contact[], days: number): NotificationItem {
    const names = contacts.map(c => c.name).join('、');
    return this.createNotification({
      type: NotificationType.UPCOMING_BIRTHDAY,
      title: '📅 即将到来的生日',
      content: `${days}天后有${contacts.length}个朋友过生日：${names}`,
      priority: NotificationPriority.NORMAL,
      metadata: this.createUpcomingMetadata(contacts, days),
      actions: [
        {
          id: 'prepare_greeting',
          label: '准备祝福',
          icon: '📝',
          style: 'primary' as 'primary' | 'secondary' | 'danger',
          action: () => this.handlePrepareGreeting(contacts)
        } as NotificationAction
      ] as NotificationAction[]
    });
  }

  /**
   * 创建AI建议通知
   */
  public createAISuggestionNotification(suggestion: string, metadata?: Record<string, string>): NotificationItem {
    return this.createNotification({
      type: NotificationType.AI_SUGGESTION,
      title: '💡 AI智能建议',
      content: suggestion,
      priority: NotificationPriority.NORMAL,
      metadata: metadata,
      actions: [
        {
          id: 'view_suggestion',
          label: '查看详情',
          icon: '👁️',
          style: 'primary' as 'primary' | 'secondary' | 'danger',
          action: () => this.handleViewSuggestion(metadata)
        } as NotificationAction
      ] as NotificationAction[]
    });
  }

  /**
   * 获取所有通知
   */
  public getAllNotifications(): NotificationItem[] {
    return [...this.notifications];
  }

  /**
   * 按类型分组通知
   */
  public getNotificationGroups(): NotificationGroup[] {
    const groups: Map<NotificationType, NotificationItem[]> = new Map();

    // 按类型分组
    this.notifications.forEach(notification => {
      if (!groups.has(notification.type)) {
        groups.set(notification.type, []);
      }
      groups.get(notification.type)!.push(notification);
    });

    // 转换为分组对象
    const result: NotificationGroup[] = [];
    groups.forEach((notifications, type) => {
      const unreadCount = notifications.filter(n => n.status === NotificationStatus.UNREAD).length;
      result.push({
        type,
        title: this.getTypeTitle(type),
        icon: this.getTypeIcon(type),
        color: this.getTypeColor(type),
        notifications,
        unreadCount
      });
    });

    // 按未读数量和优先级排序
    return result.sort((a, b) => {
      if (a.unreadCount !== b.unreadCount) {
        return b.unreadCount - a.unreadCount;
      }
      return this.getTypePriority(a.type) - this.getTypePriority(b.type);
    });
  }

  /**
   * 获取通知统计
   */
  public getNotificationStats(): NotificationStats {
    const stats: NotificationStats = {
      total: this.notifications.length,
      unread: 0,
      byType: {} as Record<NotificationType, number>,
      byPriority: {} as Record<NotificationPriority, number>
    };

    this.notifications.forEach(notification => {
      if (notification.status === NotificationStatus.UNREAD) {
        stats.unread++;
      }

      stats.byType[notification.type] = (stats.byType[notification.type] || 0) + 1;
      stats.byPriority[notification.priority] = (stats.byPriority[notification.priority] || 0) + 1;
    });

    return stats;
  }

  /**
   * 搜索通知
   */
  public searchNotifications(filter: NotificationFilter, limit = 20, offset = 0): NotificationSearchResult {
    let filtered = this.notifications;

    // 按类型过滤
    if (filter.types && filter.types.length > 0) {
      filtered = filtered.filter(n => filter.types!.includes(n.type));
    }

    // 按优先级过滤
    if (filter.priorities && filter.priorities.length > 0) {
      filtered = filtered.filter(n => filter.priorities!.includes(n.priority));
    }

    // 按状态过滤
    if (filter.status && filter.status.length > 0) {
      filtered = filtered.filter(n => filter.status!.includes(n.status));
    }

    // 按关键词过滤
    if (filter.keyword) {
      const keyword = filter.keyword.toLowerCase();
      filtered = filtered.filter(n =>
        n.title.toLowerCase().includes(keyword) ||
        n.content.toLowerCase().includes(keyword)
      );
    }

    // 按时间范围过滤
    if (filter.dateRange) {
      const start = new Date(filter.dateRange.start);
      const end = new Date(filter.dateRange.end);
      filtered = filtered.filter(n => {
        const timestamp = new Date(n.timestamp);
        return timestamp >= start && timestamp <= end;
      });
    }

    const totalCount = filtered.length;
    const notifications = filtered.slice(offset, offset + limit);

    return {
      notifications,
      totalCount,
      hasMore: offset + limit < totalCount
    };
  }

  /**
   * 标记通知为已读
   */
  public markAsRead(notificationId: string): boolean {
    const notification = this.notifications.find(n => n.id === notificationId);
    if (notification) {
      notification.status = NotificationStatus.READ;
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[NotificationCenterService] Marked notification as read: ${notificationId}`);
      return true;
    }
    return false;
  }

  /**
   * 标记所有通知为已读
   */
  public markAllAsRead(): number {
    let count = 0;
    this.notifications.forEach(notification => {
      if (notification.status === NotificationStatus.UNREAD) {
        notification.status = NotificationStatus.READ;
        count++;
      }
    });

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[NotificationCenterService] Marked ${count} notifications as read`);
    return count;
  }

  /**
   * 删除通知
   */
  public deleteNotification(notificationId: string): boolean {
    const index = this.notifications.findIndex(n => n.id === notificationId);
    if (index >= 0) {
      this.notifications.splice(index, 1);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[NotificationCenterService] Deleted notification: ${notificationId}`);
      return true;
    }
    return false;
  }

  /**
   * 清空所有通知
   */
  public clearAllNotifications(): number {
    const count = this.notifications.length;
    this.notifications = [];
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[NotificationCenterService] Cleared ${count} notifications`);
    return count;
  }

  /**
   * 更新配置
   */
  public updateConfig(newConfig: Partial<NotificationCenterConfig>): void {
    if (newConfig.maxNotifications !== undefined) this.config.maxNotifications = newConfig.maxNotifications;
    if (newConfig.autoDeleteAfterDays !== undefined) this.config.autoDeleteAfterDays = newConfig.autoDeleteAfterDays;
    if (newConfig.groupByType !== undefined) this.config.groupByType = newConfig.groupByType;
    if (newConfig.showTimestamp !== undefined) this.config.showTimestamp = newConfig.showTimestamp;
    if (newConfig.enableSound !== undefined) this.config.enableSound = newConfig.enableSound;
    if (newConfig.enableVibration !== undefined) this.config.enableVibration = newConfig.enableVibration;
    if (newConfig.enableAutoMarkAsRead !== undefined) this.config.enableAutoMarkAsRead = newConfig.enableAutoMarkAsRead;

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      '[NotificationCenterService] Config updated');
  }

  /**
   * 获取配置
   */
  public getConfig(): NotificationCenterConfig {
    return {
      maxNotifications: this.config.maxNotifications,
      autoDeleteAfterDays: this.config.autoDeleteAfterDays,
      groupByType: this.config.groupByType,
      showTimestamp: this.config.showTimestamp,
      enableSound: this.config.enableSound,
      enableVibration: this.config.enableVibration,
      enableAutoMarkAsRead: this.config.enableAutoMarkAsRead
    };
  }

  // 私有方法

  private generateId(): string {
    return `notification_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
  }

  private getTypeIcon(type: NotificationType): string {
    switch (type) {
      case NotificationType.BIRTHDAY:
        return '🎂';
      case NotificationType.UPCOMING_BIRTHDAY:
        return '📅';
      case NotificationType.REMINDER:
        return '⏰';
      case NotificationType.AI_SUGGESTION:
        return '💡';
      case NotificationType.SYSTEM:
        return '⚙️';
      case NotificationType.GREETING:
        return '💝';
      case NotificationType.DATA_BACKUP:
        return '💾';
      case NotificationType.CALENDAR_EVENT:
        return '📆';
      default:
        return '📢';
    }
  }

  private getTypeColor(type: NotificationType): string {
    switch (type) {
      case NotificationType.BIRTHDAY:
        return '#FF6B6B';
      case NotificationType.UPCOMING_BIRTHDAY:
        return '#4ECDC4';
      case NotificationType.REMINDER:
        return '#95E1A3';
      case NotificationType.AI_SUGGESTION:
        return '#FFD93D';
      case NotificationType.SYSTEM:
        return '#74B9FF';
      case NotificationType.GREETING:
        return '#FD79A8';
      case NotificationType.DATA_BACKUP:
        return '#A29BFE';
      case NotificationType.CALENDAR_EVENT:
        return '#FDCB6E';
      default:
        return '#DDD';
    }
  }

  private getTypeTitle(type: NotificationType): string {
    switch (type) {
      case NotificationType.BIRTHDAY:
        return '生日提醒';
      case NotificationType.UPCOMING_BIRTHDAY:
        return '即将到来';
      case NotificationType.REMINDER:
        return '定时提醒';
      case NotificationType.AI_SUGGESTION:
        return 'AI建议';
      case NotificationType.SYSTEM:
        return '系统消息';
      case NotificationType.GREETING:
        return '祝福相关';
      case NotificationType.DATA_BACKUP:
        return '数据备份';
      case NotificationType.CALENDAR_EVENT:
        return '日历事件';
      default:
        return '其他通知';
    }
  }

  private getTypePriority(type: NotificationType): number {
    switch (type) {
      case NotificationType.BIRTHDAY:
        return 1;
      case NotificationType.UPCOMING_BIRTHDAY:
        return 2;
      case NotificationType.REMINDER:
        return 3;
      case NotificationType.AI_SUGGESTION:
        return 4;
      case NotificationType.GREETING:
        return 5;
      case NotificationType.CALENDAR_EVENT:
        return 6;
      case NotificationType.DATA_BACKUP:
        return 7;
      case NotificationType.SYSTEM:
        return 8;
      default:
        return 99;
    }
  }

  private cleanupOldNotifications(): void {
    const maxNotifications = this.config.maxNotifications;
    if (this.notifications.length > maxNotifications) {
      this.notifications = this.notifications.slice(0, maxNotifications);
    }

    // 删除过期通知
    const cutoffDate = new Date();
    cutoffDate.setDate(cutoffDate.getDate() - this.config.autoDeleteAfterDays);

    this.notifications = this.notifications.filter(notification => {
      const notificationDate = new Date(notification.timestamp);
      return notificationDate > cutoffDate;
    });
  }

  private initializeTestData(): void {
    // 创建一些测试通知数据
    this.createNotification({
      type: NotificationType.SYSTEM,
      title: '欢迎使用生日提醒助手',
      content: '感谢您选择生日提醒助手！已为您开启智能提醒功能。',
      priority: NotificationPriority.NORMAL
    });

    this.createNotification({
      type: NotificationType.AI_SUGGESTION,
      title: '建议优化提醒设置',
      content: '检测到您有多个农历生日联系人，建议设置提前7天提醒以准确计算日期。',
      priority: NotificationPriority.NORMAL
    });
  }

  // 通知操作处理方法

  private async handleSendGreeting(contactId: string): Promise<void> {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[NotificationCenterService] Handling send greeting for contact: ${contactId}`);
    // 这里可以集成到祝福生成页面
  }

  private async handleDismissNotification(): Promise<void> {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      '[NotificationCenterService] Handling dismiss notification');
  }

  private async handlePrepareGreeting(contacts: Contact[]): Promise<void> {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      `[NotificationCenterService] Handling prepare greeting for ${contacts.length} contacts`);
  }

  private async handleViewSuggestion(metadata?: Record<string, string>): Promise<void> {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
      '[NotificationCenterService] Handling view suggestion');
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