/**
 * 桌面快捷方式管理器
 * 提供动态快捷方式创建、管理和更新功能
 */

import { shortcutManager } from '@kit.AbilityKit';
import { Want } from '@kit.AbilityKit';
import { ShortcutInfo } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { Contact } from '../../common/types/ContactTypes';
import { ContactService } from '../data/ContactService';
import { LogConstants } from '../../common/constants/AppConstants';

/**
 * 快捷方式类型枚举
 */
export enum ShortcutType {
  ADD_CONTACT = 'add_contact',
  VIEW_TODAY_BIRTHDAYS = 'view_today_birthdays',
  QUICK_GREETING = 'quick_greeting',
  OPEN_CALENDAR = 'open_calendar',
  VIEW_STATISTICS = 'view_statistics'
}

/**
 * 快捷方式配置接口
 */
export interface ShortcutConfig {
  id: string;
  type: ShortcutType;
  label: string;
  description: string;
  icon: string;
  targetPage: string;
  params?: Record<string, any>;
  isStatic?: boolean;
  priority: number;
}

export class ShortcutManager {
  private static instance: ShortcutManager;
  private contactService = ContactService.getInstance();
  private shortcuts: Map<string, ShortcutConfig> = new Map();
  private maxShortcuts: number = 4; // 系统限制的最大快捷方式数量

  private constructor() {
    this.initializeShortcuts();
  }

  public static getInstance(): ShortcutManager {
    if (!ShortcutManager.instance) {
      ShortcutManager.instance = new ShortcutManager();
    }
    return ShortcutManager.instance;
  }

  /**
   * 初始化快捷方式
   */
  private async initializeShortcuts(): Promise<void> {
    try {
      // 设置静态快捷方式
      await this.setupStaticShortcuts();
      
      // 创建动态快捷方式
      await this.createDynamicShortcuts();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'ShortcutManager initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize ShortcutManager: ${error}`);
    }
  }

  /**
   * 设置静态快捷方式
   */
  private async setupStaticShortcuts(): Promise<void> {
    // 静态快捷方式在module.json5中配置，这里记录配置信息
    const staticShortcuts: ShortcutConfig[] = [
      {
        id: 'add_contact',
        type: ShortcutType.ADD_CONTACT,
        label: '添加联系人',
        description: '快速添加新的联系人',
        icon: 'ic_add_person',
        targetPage: 'pages/contact/AddContactPage',
        isStatic: true,
        priority: 1
      },
      {
        id: 'today_birthdays',
        type: ShortcutType.VIEW_TODAY_BIRTHDAYS,
        label: '今日生日',
        description: '查看今天的生日',
        icon: 'ic_today',
        targetPage: 'pages/main/HomePage',
        params: { filter: 'today' },
        isStatic: true,
        priority: 2
      }
    ];

    staticShortcuts.forEach(shortcut => {
      this.shortcuts.set(shortcut.id, shortcut);
    });

    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Static shortcuts configured');
  }

  /**
   * 创建动态快捷方式
   */
  async createDynamicShortcuts(): Promise<void> {
    try {
      // 获取当前动态数据
      const upcomingBirthdays = await this.getUpcomingBirthdays();
      const dynamicShortcuts: ShortcutInfo[] = [];

      // 快速祝福快捷方式
      if (upcomingBirthdays.length > 0) {
        const todayBirthday = upcomingBirthdays.find(b => this.isToday(b.birthday.date));
        
        if (todayBirthday) {
          dynamicShortcuts.push({
            id: 'quick_greeting_today',
            shortLabel: `祝福${todayBirthday.name}`,
            longLabel: `为${todayBirthday.name}发送生日祝福`,
            iconId: $r('app.media.ic_cake'),
            wants: [{
              bundleName: 'com.harmonyos.birthdayreminder',
              abilityName: 'EntryAbility',
              parameters: {
                action: 'quickGreeting',
                contactId: todayBirthday.id,
                contactName: todayBirthday.name
              }
            }]
          });
        }
      }

      // 日历查看快捷方式
      dynamicShortcuts.push({
        id: 'open_calendar',
        shortLabel: '生日日历',
        longLabel: '查看生日日历',
        iconId: $r('app.media.ic_calendar'),
        wants: [{
          bundleName: 'com.harmonyos.birthdayreminder',
          abilityName: 'EntryAbility',
          parameters: {
            action: 'openCalendar'
          }
        }]
      });

      // 统计查看快捷方式
      dynamicShortcuts.push({
        id: 'view_statistics',
        shortLabel: '数据统计',
        longLabel: '查看生日统计数据',
        iconId: $r('app.media.ic_statistics'),
        wants: [{
          bundleName: 'com.harmonyos.birthdayreminder',
          abilityName: 'EntryAbility',
          parameters: {
            action: 'viewStatistics'
          }
        }]
      });

      // 限制快捷方式数量
      const shortcutsToAdd = dynamicShortcuts.slice(0, this.maxShortcuts - 2); // 减去静态快捷方式数量

      // 发布动态快捷方式
      await shortcutManager.setShortcuts(shortcutsToAdd);

      // 记录动态快捷方式配置
      shortcutsToAdd.forEach(shortcut => {
        const config: ShortcutConfig = {
          id: shortcut.id,
          type: this.getShortcutTypeById(shortcut.id),
          label: shortcut.shortLabel || '',
          description: shortcut.longLabel || '',
          icon: 'dynamic_icon',
          targetPage: '',
          params: shortcut.wants?.[0]?.parameters,
          isStatic: false,
          priority: 3
        };
        this.shortcuts.set(shortcut.id, config);
      });

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Created ${shortcutsToAdd.length} dynamic shortcuts`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create dynamic shortcuts: ${error}`);
    }
  }

  /**
   * 更新特定联系人的快捷方式
   */
  async updateContactShortcut(contact: Contact): Promise<void> {
    try {
      // 如果今天是该联系人的生日，创建特定的快捷方式
      if (this.isToday(contact.birthday.date)) {
        const shortcut: ShortcutInfo = {
          id: `greeting_${contact.id}`,
          shortLabel: `祝福${contact.name}`,
          longLabel: `为${contact.name}发送生日祝福`,
          iconId: $r('app.media.ic_cake'),
          wants: [{
            bundleName: 'com.harmonyos.birthdayreminder',
            abilityName: 'EntryAbility',
            parameters: {
              action: 'quickGreeting',
              contactId: contact.id,
              contactName: contact.name
            }
          }]
        };

        await shortcutManager.addShortcut(shortcut);

        // 记录配置
        const config: ShortcutConfig = {
          id: shortcut.id,
          type: ShortcutType.QUICK_GREETING,
          label: shortcut.shortLabel || '',
          description: shortcut.longLabel || '',
          icon: 'ic_cake',
          targetPage: '',
          params: { contactId: contact.id },
          isStatic: false,
          priority: 1
        };
        this.shortcuts.set(shortcut.id, config);

        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
          `Updated shortcut for contact: ${contact.name}`);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to update contact shortcut: ${error}`);
    }
  }

  /**
   * 移除过期的快捷方式
   */
  async removeExpiredShortcuts(): Promise<void> {
    try {
      const currentShortcuts = await shortcutManager.getShortcuts();
      const shortcutsToRemove: string[] = [];

      for (const shortcut of currentShortcuts) {
        // 检查生日祝福类快捷方式是否过期
        if (shortcut.id.startsWith('greeting_')) {
          const contactId = shortcut.wants?.[0]?.parameters?.contactId;
          if (contactId) {
            const contact = await this.contactService.getContact(contactId);
            if (!contact || !this.isToday(contact.birthday.date)) {
              shortcutsToRemove.push(shortcut.id);
            }
          }
        }
      }

      // 移除过期的快捷方式
      for (const shortcutId of shortcutsToRemove) {
        await shortcutManager.removeShortcut(shortcutId);
        this.shortcuts.delete(shortcutId);
      }

      if (shortcutsToRemove.length > 0) {
        hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
          `Removed ${shortcutsToRemove.length} expired shortcuts`);
      }
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Failed to remove expired shortcuts: ${error}`);
    }
  }

  /**
   * 获取所有快捷方式配置
   */
  getAllShortcuts(): ShortcutConfig[] {
    return Array.from(this.shortcuts.values()).sort((a, b) => a.priority - b.priority);
  }

  /**
   * 启用快捷方式
   */
  async enableShortcut(shortcutId: string): Promise<void> {
    try {
      await shortcutManager.enableShortcut(shortcutId);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Shortcut enabled: ${shortcutId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to enable shortcut: ${error}`);
    }
  }

  /**
   * 禁用快捷方式
   */
  async disableShortcut(shortcutId: string): Promise<void> {
    try {
      await shortcutManager.disableShortcut(shortcutId);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Shortcut disabled: ${shortcutId}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to disable shortcut: ${error}`);
    }
  }

  /**
   * 每日更新快捷方式
   */
  async dailyUpdate(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Starting daily shortcut update');
      
      // 移除过期的快捷方式
      await this.removeExpiredShortcuts();
      
      // 重新创建动态快捷方式
      await this.createDynamicShortcuts();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Daily shortcut update completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Daily shortcut update failed: ${error}`);
    }
  }

  /**
   * 创建自定义快捷方式
   */
  async createCustomShortcut(config: Partial<ShortcutConfig>): Promise<string> {
    try {
      const shortcutId = `custom_${Date.now()}`;
      const shortcut: ShortcutInfo = {
        id: shortcutId,
        shortLabel: config.label || '自定义快捷方式',
        longLabel: config.description || '自定义快捷方式描述',
        iconId: $r('app.media.ic_shortcut'),
        wants: [{
          bundleName: 'com.harmonyos.birthdayreminder',
          abilityName: 'EntryAbility',
          parameters: config.params || {}
        }]
      };

      await shortcutManager.addShortcut(shortcut);

      // 记录配置
      const fullConfig: ShortcutConfig = {
        id: shortcutId,
        type: config.type || ShortcutType.ADD_CONTACT,
        label: config.label || '',
        description: config.description || '',
        icon: config.icon || 'ic_shortcut',
        targetPage: config.targetPage || '',
        params: config.params,
        isStatic: false,
        priority: config.priority || 5
      };
      this.shortcuts.set(shortcutId, fullConfig);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Custom shortcut created: ${shortcutId}`);
      
      return shortcutId;
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to create custom shortcut: ${error}`);
      throw error;
    }
  }

  /**
   * 处理快捷方式点击
   */
  async handleShortcutClick(shortcutId: string, params: Record<string, any> = {}): Promise<void> {
    try {
      const config = this.shortcuts.get(shortcutId);
      if (!config) {
        hilog.warn(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Unknown shortcut clicked: ${shortcutId}`);
        return;
      }

      // 记录快捷方式使用统计
      await this.recordShortcutUsage(shortcutId, config.type);

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Shortcut clicked: ${shortcutId}, type: ${config.type}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to handle shortcut click: ${error}`);
    }
  }

  // 私有辅助方法

  /**
   * 获取即将到来的生日
   */
  private async getUpcomingBirthdays(): Promise<Contact[]> {
    try {
      const contacts = await this.contactService.searchContacts({ pageSize: 100 });
      return contacts.filter(contact => {
        if (!contact.birthday.date) return false;
        const daysUntil = this.calculateDaysUntil(contact.birthday.date);
        return daysUntil <= 7; // 一周内的生日
      });
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get upcoming birthdays: ${error}`);
      return [];
    }
  }

  /**
   * 判断是否是今天
   */
  private isToday(dateStr: string): boolean {
    const today = new Date();
    const birthday = new Date(dateStr);
    const thisYear = today.getFullYear();
    const thisYearBirthday = new Date(thisYear, birthday.getMonth(), birthday.getDate());
    
    return thisYearBirthday.toDateString() === today.toDateString();
  }

  /**
   * 计算距离生日的天数
   */
  private calculateDaysUntil(dateStr: string): number {
    const birthday = new Date(dateStr);
    const today = new Date();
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
   * 根据ID获取快捷方式类型
   */
  private getShortcutTypeById(shortcutId: string): ShortcutType {
    if (shortcutId.includes('greeting')) return ShortcutType.QUICK_GREETING;
    if (shortcutId.includes('calendar')) return ShortcutType.OPEN_CALENDAR;
    if (shortcutId.includes('statistics')) return ShortcutType.VIEW_STATISTICS;
    return ShortcutType.ADD_CONTACT;
  }

  /**
   * 记录快捷方式使用统计
   */
  private async recordShortcutUsage(shortcutId: string, type: ShortcutType): Promise<void> {
    try {
      // TODO: 实现使用统计记录
      const usage = {
        shortcutId,
        type,
        timestamp: new Date().toISOString(),
        count: 1
      };
      
      hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
        `Shortcut usage recorded: ${JSON.stringify(usage)}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to record shortcut usage: ${error}`);
    }
  }

  /**
   * 启动定期更新
   */
  startPeriodicUpdate(): void {
    // 每天凌晨1点更新快捷方式
    const scheduleUpdate = () => {
      const now = new Date();
      const tomorrow = new Date(now);
      tomorrow.setDate(tomorrow.getDate() + 1);
      tomorrow.setHours(1, 0, 0, 0);

      const msUntilUpdate = tomorrow.getTime() - now.getTime();

      setTimeout(async () => {
        await this.dailyUpdate();
        // 设置下次更新
        setInterval(() => this.dailyUpdate(), 24 * 60 * 60 * 1000);
      }, msUntilUpdate);
    };

    scheduleUpdate();
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Periodic shortcut update scheduled');
  }

  /**
   * 清理资源
   */
  async cleanup(): Promise<void> {
    try {
      // 清理所有动态快捷方式
      const dynamicShortcuts = Array.from(this.shortcuts.values()).filter(s => !s.isStatic);
      
      for (const shortcut of dynamicShortcuts) {
        await shortcutManager.removeShortcut(shortcut.id);
      }

      this.shortcuts.clear();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'ShortcutManager cleanup completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to cleanup ShortcutManager: ${error}`);
    }
  }
}