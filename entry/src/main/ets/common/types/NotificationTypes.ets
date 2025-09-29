/**
 * 通知中心相关类型定义
 * 定义通知管理功能中使用的类型和接口
 */

// 通知类型枚举
export enum NotificationType {
  BIRTHDAY = 'birthday',           // 生日提醒
  UPCOMING_BIRTHDAY = 'upcoming',  // 即将到来的生日
  REMINDER = 'reminder',           // 定时提醒
  AI_SUGGESTION = 'ai_suggestion', // AI建议
  SYSTEM = 'system',               // 系统通知
  GREETING = 'greeting',           // 祝福相关
  DATA_BACKUP = 'data_backup',     // 数据备份
  CALENDAR_EVENT = 'calendar_event' // 日历事件
}

// 通知优先级
export enum NotificationPriority {
  LOW = 'low',
  NORMAL = 'normal',
  HIGH = 'high',
  URGENT = 'urgent'
}

// 通知状态
export enum NotificationStatus {
  UNREAD = 'unread',
  READ = 'read',
  DISMISSED = 'dismissed',
  ARCHIVED = 'archived'
}

// 通知创建参数接口
export interface NotificationCreationParams {
  type: NotificationType;
  title: string;
  content: string;
  priority?: NotificationPriority;
  relatedContactId?: string;
  actionUrl?: string;
  metadata?: Record<string, string>;
  actions?: NotificationAction[];
}

// 通知项接口
export interface NotificationItem {
  id: string;
  type: NotificationType;
  title: string;
  content: string;
  priority: NotificationPriority;
  status: NotificationStatus;
  timestamp: string;
  expiresAt?: string;
  actionUrl?: string;
  relatedContactId?: string;
  metadata?: Record<string, string>;
  icon?: string;
  iconColor?: string;
  actions?: NotificationAction[];
}

// 通知操作
export interface NotificationAction {
  id: string;
  label: string;
  icon?: string;
  action: () => void | Promise<void>;
  style?: 'primary' | 'secondary' | 'danger';
}

// 通知分组
export interface NotificationGroup {
  type: NotificationType;
  title: string;
  icon: string;
  color: string;
  notifications: NotificationItem[];
  unreadCount: number;
}

// 通知统计
export interface NotificationStats {
  total: number;
  unread: number;
  byType: Record<NotificationType, number>;
  byPriority: Record<NotificationPriority, number>;
}

// 通知中心配置
export interface NotificationCenterConfig {
  maxNotifications: number;
  autoDeleteAfterDays: number;
  groupByType: boolean;
  showTimestamp: boolean;
  enableSound: boolean;
  enableVibration: boolean;
  enableAutoMarkAsRead: boolean;
}

// 日期范围接口
export interface DateRange {
  start: string;
  end: string;
}

// 通知过滤器
export interface NotificationFilter {
  types?: NotificationType[];
  priorities?: NotificationPriority[];
  status?: NotificationStatus[];
  dateRange?: DateRange;
  keyword?: string;
}

// 通知搜索结果
export interface NotificationSearchResult {
  notifications: NotificationItem[];
  totalCount: number;
  hasMore: boolean;
}