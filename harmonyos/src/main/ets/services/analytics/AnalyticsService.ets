/**
 * 数据统计分析服务
 * 提供用户行为分析、生日提醒统计、使用情况报告等功能
 */

import { Contact } from '../../common/types/ContactTypes';
import { Greeting } from '../../common/types/GreetingTypes';
import { ContactService } from '../data/ContactService';
import { GreetingService } from '../greeting/GreetingService';
import { PreferencesService } from '../storage/PreferencesService';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants, StorageConstants } from '../../common/constants/AppConstants';

/**
 * 统计数据类型
 */
export interface StatisticsData {
  overview: OverviewStats;
  birthday: BirthdayStats;
  greeting: GreetingStats;
  usage: UsageStats;
  trend: TrendStats;
}

/**
 * 总览统计
 */
export interface OverviewStats {
  totalContacts: number;
  totalGreetings: number;
  upcomingBirthdays: number;
  thisMonthBirthdays: number;
  thisWeekBirthdays: number;
  todayBirthdays: number;
  averageAge: number;
  oldestPerson: string;
  youngestPerson: string;
}

/**
 * 生日统计
 */
export interface BirthdayStats {
  monthlyDistribution: { month: number; count: number; percentage: number }[];
  ageDistribution: { ageGroup: string; count: number; percentage: number }[];
  relationDistribution: { relation: string; count: number; percentage: number }[];
  zodiacDistribution: { zodiac: string; count: number; percentage: number }[];
  upcomingList: { contact: Contact; daysUntil: number }[];
  missedBirthdays: { contact: Contact; daysMissed: number }[];
}

/**
 * 祝福语统计
 */
export interface GreetingStats {
  totalGenerated: number;
  totalUsed: number;
  averageRating: number;
  popularStyles: { style: string; count: number; percentage: number }[];
  popularOccasions: { occasion: string; count: number; percentage: number }[];
  recentActivity: { date: string; count: number }[];
  topRatedGreetings: Greeting[];
  mostUsedGreetings: Greeting[];
}

/**
 * 使用情况统计
 */
export interface UsageStats {
  dailyActiveTime: number;
  weeklyActiveTime: number;
  monthlyActiveTime: number;
  totalLaunches: number;
  averageSessionDuration: number;
  featureUsage: { feature: string; count: number; percentage: number }[];
  lastActiveDate: string;
  streakDays: number;
}

/**
 * 趋势统计
 */
export interface TrendStats {
  contactsGrowth: { period: string; count: number; change: number }[];
  greetingsGrowth: { period: string; count: number; change: number }[];
  usageGrowth: { period: string; sessions: number; change: number }[];
  monthlyActivity: { month: string; activities: number }[];
}

/**
 * 使用行为事件
 */
export interface UsageEvent {
  eventType: 'app_launch' | 'contact_add' | 'contact_edit' | 'greeting_generate' | 'greeting_use' | 'feature_use';
  eventData?: any;
  timestamp: string;
  sessionId: string;
}

export class AnalyticsService {
  private static instance: AnalyticsService;
  private contactService = ContactService.getInstance();
  private greetingService = GreetingService.getInstance();
  private preferencesService = PreferencesService.getInstance();
  private currentSessionId: string = '';
  private sessionStartTime: number = 0;
  private usageEvents: UsageEvent[] = [];

  private constructor() {
    this.initializeService();
  }

  public static getInstance(): AnalyticsService {
    if (!AnalyticsService.instance) {
      AnalyticsService.instance = new AnalyticsService();
    }
    return AnalyticsService.instance;
  }

  /**
   * 初始化服务
   */
  private async initializeService(): Promise<void> {
    try {
      this.startNewSession();
      await this.loadStoredEvents();
      this.startPeriodicSave();
      
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'AnalyticsService initialized');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize AnalyticsService: ${error}`);
    }
  }

  /**
   * 开始新会话
   */
  private startNewSession(): void {
    this.currentSessionId = `session_${Date.now()}_${Math.random().toString(36).substr(2, 9)}`;
    this.sessionStartTime = Date.now();
    
    this.trackEvent('app_launch', {
      sessionId: this.currentSessionId,
      timestamp: new Date().toISOString()
    });
  }

  /**
   * 记录使用事件
   */
  trackEvent(eventType: UsageEvent['eventType'], eventData?: any): void {
    const event: UsageEvent = {
      eventType,
      eventData,
      timestamp: new Date().toISOString(),
      sessionId: this.currentSessionId
    };

    this.usageEvents.push(event);
    
    hilog.debug(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 
      `Event tracked: ${eventType}`);
  }

  /**
   * 获取完整统计数据
   */
  async getStatisticsData(): Promise<StatisticsData> {
    try {
      const [overview, birthday, greeting, usage, trend] = await Promise.all([
        this.getOverviewStats(),
        this.getBirthdayStats(),
        this.getGreetingStats(),
        this.getUsageStats(),
        this.getTrendStats()
      ]);

      return {
        overview,
        birthday,
        greeting,
        usage,
        trend
      };
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to get statistics data: ${error}`);
      throw error;
    }
  }

  /**
   * 获取总览统计
   */
  async getOverviewStats(): Promise<OverviewStats> {
    const contacts = await this.contactService.searchContacts({ pageSize: 10000 });
    const greetings = await this.greetingService.searchGreetings({ pageSize: 10000 });
    
    const now = new Date();
    const todayBirthdays = this.filterBirthdaysByDays(contacts, 0);
    const thisWeekBirthdays = this.filterBirthdaysByDays(contacts, 7);
    const thisMonthBirthdays = this.filterBirthdaysByMonth(contacts, now.getMonth());
    const upcomingBirthdays = this.filterBirthdaysByDays(contacts, 30);

    // 计算平均年龄
    const ages = contacts
      .filter(c => c.birthday.date)
      .map(c => this.calculateAge(c.birthday.date))
      .filter(age => age > 0);
    
    const averageAge = ages.length > 0 ? Math.round(ages.reduce((sum, age) => sum + age, 0) / ages.length) : 0;

    // 找出最年长和最年轻的人
    let oldestPerson = '';
    let youngestPerson = '';
    
    if (ages.length > 0) {
      const maxAge = Math.max(...ages);
      const minAge = Math.min(...ages);
      
      const oldest = contacts.find(c => c.birthday.date && this.calculateAge(c.birthday.date) === maxAge);
      const youngest = contacts.find(c => c.birthday.date && this.calculateAge(c.birthday.date) === minAge);
      
      oldestPerson = oldest ? `${oldest.name} (${maxAge}岁)` : '';
      youngestPerson = youngest ? `${youngest.name} (${minAge}岁)` : '';
    }

    return {
      totalContacts: contacts.length,
      totalGreetings: greetings.length,
      upcomingBirthdays: upcomingBirthdays.length,
      thisMonthBirthdays: thisMonthBirthdays.length,
      thisWeekBirthdays: thisWeekBirthdays.length,
      todayBirthdays: todayBirthdays.length,
      averageAge,
      oldestPerson,
      youngestPerson
    };
  }

  /**
   * 获取生日统计
   */
  async getBirthdayStats(): Promise<BirthdayStats> {
    const contacts = await this.contactService.searchContacts({ pageSize: 10000 });
    const validContacts = contacts.filter(c => c.birthday.date);

    // 月份分布
    const monthlyDistribution = this.calculateMonthlyDistribution(validContacts);
    
    // 年龄分布
    const ageDistribution = this.calculateAgeDistribution(validContacts);
    
    // 关系分布
    const relationDistribution = this.calculateRelationDistribution(validContacts);
    
    // 星座分布
    const zodiacDistribution = this.calculateZodiacDistribution(validContacts);
    
    // 即将到来的生日
    const upcomingList = this.getUpcomingBirthdaysList(validContacts, 30);
    
    // 错过的生日（最近30天内）
    const missedBirthdays = this.getMissedBirthdays(validContacts, 30);

    return {
      monthlyDistribution,
      ageDistribution,
      relationDistribution,
      zodiacDistribution,
      upcomingList,
      missedBirthdays
    };
  }

  /**
   * 获取祝福语统计
   */
  async getGreetingStats(): Promise<GreetingStats> {
    const greetings = await this.greetingService.searchGreetings({ pageSize: 10000 });

    const totalGenerated = greetings.length;
    const totalUsed = greetings.reduce((sum, g) => sum + g.usageCount, 0);
    const averageRating = greetings.length > 0 
      ? greetings.reduce((sum, g) => sum + g.rating, 0) / greetings.length 
      : 0;

    // 热门样式统计
    const styleMap = new Map<string, number>();
    greetings.forEach(g => {
      if (g.style) {
        styleMap.set(g.style, (styleMap.get(g.style) || 0) + 1);
      }
    });
    
    const popularStyles = Array.from(styleMap.entries())
      .map(([style, count]) => ({
        style,
        count,
        percentage: Math.round((count / greetings.length) * 100)
      }))
      .sort((a, b) => b.count - a.count)
      .slice(0, 5);

    // 热门场合统计
    const occasionMap = new Map<string, number>();
    greetings.forEach(g => {
      if (g.occasion) {
        occasionMap.set(g.occasion, (occasionMap.get(g.occasion) || 0) + 1);
      }
    });
    
    const popularOccasions = Array.from(occasionMap.entries())
      .map(([occasion, count]) => ({
        occasion,
        count,
        percentage: Math.round((count / greetings.length) * 100)
      }))
      .sort((a, b) => b.count - a.count)
      .slice(0, 5);

    // 最近活动（按天统计）
    const recentActivity = this.calculateRecentActivity(greetings, 7);

    // 评分最高的祝福语
    const topRatedGreetings = [...greetings]
      .sort((a, b) => b.rating - a.rating)
      .slice(0, 5);

    // 使用最多的祝福语
    const mostUsedGreetings = [...greetings]
      .sort((a, b) => b.usageCount - a.usageCount)
      .slice(0, 5);

    return {
      totalGenerated,
      totalUsed,
      averageRating: Math.round(averageRating * 10) / 10,
      popularStyles,
      popularOccasions,
      recentActivity,
      topRatedGreetings,
      mostUsedGreetings
    };
  }

  /**
   * 获取使用情况统计
   */
  async getUsageStats(): Promise<UsageStats> {
    // 从存储中获取历史使用数据
    const storedStats = await this.getStoredUsageStats();
    
    // 计算当前会话时长
    const currentSessionDuration = Date.now() - this.sessionStartTime;
    
    // 统计功能使用情况
    const featureUsage = this.calculateFeatureUsage();
    
    // 计算连续使用天数
    const streakDays = await this.calculateStreakDays();

    return {
      dailyActiveTime: storedStats.dailyActiveTime + currentSessionDuration,
      weeklyActiveTime: storedStats.weeklyActiveTime + currentSessionDuration,
      monthlyActiveTime: storedStats.monthlyActiveTime + currentSessionDuration,
      totalLaunches: storedStats.totalLaunches + 1,
      averageSessionDuration: storedStats.averageSessionDuration,
      featureUsage,
      lastActiveDate: new Date().toISOString().split('T')[0],
      streakDays
    };
  }

  /**
   * 获取趋势统计
   */
  async getTrendStats(): Promise<TrendStats> {
    // 联系人增长趋势（最近12个月）
    const contactsGrowth = await this.calculateContactsGrowth(12);
    
    // 祝福语增长趋势
    const greetingsGrowth = await this.calculateGreetingsGrowth(12);
    
    // 使用量增长趋势
    const usageGrowth = await this.calculateUsageGrowth(12);
    
    // 月度活动统计
    const monthlyActivity = await this.calculateMonthlyActivity(12);

    return {
      contactsGrowth,
      greetingsGrowth,
      usageGrowth,
      monthlyActivity
    };
  }

  /**
   * 生成使用报告
   */
  async generateUsageReport(period: 'week' | 'month' | 'year'): Promise<string> {
    const stats = await this.getStatisticsData();
    
    const report = this.formatUsageReport(stats, period);
    
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Usage report generated for ${period}`);
    
    return report;
  }

  /**
   * 导出统计数据
   */
  async exportStatistics(format: 'json' | 'csv'): Promise<string> {
    const stats = await this.getStatisticsData();
    
    if (format === 'json') {
      return JSON.stringify(stats, null, 2);
    } else {
      return this.convertToCSV(stats);
    }
  }

  // 私有辅助方法

  private filterBirthdaysByDays(contacts: Contact[], days: number): Contact[] {
    const now = new Date();
    return contacts.filter(contact => {
      if (!contact.birthday.date) return false;
      
      const daysUntil = this.calculateDaysUntilBirthday(contact.birthday.date, now);
      return daysUntil <= days;
    });
  }

  private filterBirthdaysByMonth(contacts: Contact[], month: number): Contact[] {
    return contacts.filter(contact => {
      if (!contact.birthday.date) return false;
      
      const birthday = new Date(contact.birthday.date);
      return birthday.getMonth() === month;
    });
  }

  private calculateAge(birthdayStr: string): number {
    const birthday = new Date(birthdayStr);
    const today = new Date();
    let age = today.getFullYear() - birthday.getFullYear();
    
    const monthDiff = today.getMonth() - birthday.getMonth();
    if (monthDiff < 0 || (monthDiff === 0 && today.getDate() < birthday.getDate())) {
      age--;
    }
    
    return age;
  }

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

  private calculateMonthlyDistribution(contacts: Contact[]): { month: number; count: number; percentage: number }[] {
    const distribution = new Array(12).fill(0);
    
    contacts.forEach(contact => {
      if (contact.birthday.date) {
        const month = new Date(contact.birthday.date).getMonth();
        distribution[month]++;
      }
    });

    return distribution.map((count, month) => ({
      month: month + 1,
      count,
      percentage: Math.round((count / contacts.length) * 100)
    }));
  }

  private calculateAgeDistribution(contacts: Contact[]): { ageGroup: string; count: number; percentage: number }[] {
    const ageGroups = {
      '0-18': 0,
      '19-30': 0,
      '31-45': 0,
      '46-60': 0,
      '61+': 0
    };

    contacts.forEach(contact => {
      if (contact.birthday.date) {
        const age = this.calculateAge(contact.birthday.date);
        
        if (age <= 18) ageGroups['0-18']++;
        else if (age <= 30) ageGroups['19-30']++;
        else if (age <= 45) ageGroups['31-45']++;
        else if (age <= 60) ageGroups['46-60']++;
        else ageGroups['61+']++;
      }
    });

    return Object.entries(ageGroups).map(([ageGroup, count]) => ({
      ageGroup,
      count,
      percentage: Math.round((count / contacts.length) * 100)
    }));
  }

  private calculateRelationDistribution(contacts: Contact[]): { relation: string; count: number; percentage: number }[] {
    const relationMap = new Map<string, number>();
    
    contacts.forEach(contact => {
      const relation = contact.relation || '未分类';
      relationMap.set(relation, (relationMap.get(relation) || 0) + 1);
    });

    return Array.from(relationMap.entries())
      .map(([relation, count]) => ({
        relation,
        count,
        percentage: Math.round((count / contacts.length) * 100)
      }))
      .sort((a, b) => b.count - a.count);
  }

  private calculateZodiacDistribution(contacts: Contact[]): { zodiac: string; count: number; percentage: number }[] {
    const zodiacMap = new Map<string, number>();
    
    contacts.forEach(contact => {
      if (contact.birthday.date) {
        const zodiac = this.getZodiacSign(contact.birthday.date);
        zodiacMap.set(zodiac, (zodiacMap.get(zodiac) || 0) + 1);
      }
    });

    return Array.from(zodiacMap.entries())
      .map(([zodiac, count]) => ({
        zodiac,
        count,
        percentage: Math.round((count / contacts.length) * 100)
      }))
      .sort((a, b) => b.count - a.count);
  }

  private getZodiacSign(birthdayStr: string): string {
    const birthday = new Date(birthdayStr);
    const month = birthday.getMonth() + 1;
    const day = birthday.getDate();

    const zodiacSigns = [
      { name: '水瓶座', start: [1, 20], end: [2, 18] },
      { name: '双鱼座', start: [2, 19], end: [3, 20] },
      { name: '白羊座', start: [3, 21], end: [4, 19] },
      { name: '金牛座', start: [4, 20], end: [5, 20] },
      { name: '双子座', start: [5, 21], end: [6, 21] },
      { name: '巨蟹座', start: [6, 22], end: [7, 22] },
      { name: '狮子座', start: [7, 23], end: [8, 22] },
      { name: '处女座', start: [8, 23], end: [9, 22] },
      { name: '天秤座', start: [9, 23], end: [10, 23] },
      { name: '天蝎座', start: [10, 24], end: [11, 22] },
      { name: '射手座', start: [11, 23], end: [12, 21] },
      { name: '摩羯座', start: [12, 22], end: [1, 19] }
    ];

    for (const sign of zodiacSigns) {
      const [startMonth, startDay] = sign.start;
      const [endMonth, endDay] = sign.end;
      
      if (sign.name === '摩羯座') {
        if ((month === startMonth && day >= startDay) || (month === endMonth && day <= endDay)) {
          return sign.name;
        }
      } else {
        if (month === startMonth && day >= startDay) return sign.name;
        if (month === endMonth && day <= endDay) return sign.name;
      }
    }

    return '未知';
  }

  private getUpcomingBirthdaysList(contacts: Contact[], days: number): { contact: Contact; daysUntil: number }[] {
    const now = new Date();
    return contacts
      .map(contact => ({
        contact,
        daysUntil: this.calculateDaysUntilBirthday(contact.birthday.date, now)
      }))
      .filter(item => item.daysUntil <= days)
      .sort((a, b) => a.daysUntil - b.daysUntil);
  }

  private getMissedBirthdays(contacts: Contact[], days: number): { contact: Contact; daysMissed: number }[] {
    // TODO: 实现获取错过的生日列表
    return [];
  }

  private calculateRecentActivity(greetings: Greeting[], days: number): { date: string; count: number }[] {
    const activity = new Map<string, number>();
    const today = new Date();
    
    for (let i = 0; i < days; i++) {
      const date = new Date(today);
      date.setDate(date.getDate() - i);
      const dateStr = date.toISOString().split('T')[0];
      
      const dayGreetings = greetings.filter(g => 
        g.createdAt && g.createdAt.startsWith(dateStr)
      ).length;
      
      activity.set(dateStr, dayGreetings);
    }

    return Array.from(activity.entries())
      .map(([date, count]) => ({ date, count }))
      .sort((a, b) => a.date.localeCompare(b.date));
  }

  private calculateFeatureUsage(): { feature: string; count: number; percentage: number }[] {
    const featureMap = new Map<string, number>();
    
    this.usageEvents.forEach(event => {
      const feature = this.mapEventToFeature(event.eventType);
      featureMap.set(feature, (featureMap.get(feature) || 0) + 1);
    });

    const totalEvents = this.usageEvents.length;
    
    return Array.from(featureMap.entries())
      .map(([feature, count]) => ({
        feature,
        count,
        percentage: Math.round((count / totalEvents) * 100)
      }))
      .sort((a, b) => b.count - a.count);
  }

  private mapEventToFeature(eventType: string): string {
    const featureMap: Record<string, string> = {
      'app_launch': '应用启动',
      'contact_add': '添加联系人',
      'contact_edit': '编辑联系人',
      'greeting_generate': '生成祝福语',
      'greeting_use': '使用祝福语',
      'feature_use': '功能使用'
    };

    return featureMap[eventType] || '其他';
  }

  private async calculateStreakDays(): Promise<number> {
    // TODO: 实现连续使用天数计算
    return 0;
  }

  private async getStoredUsageStats(): Promise<UsageStats> {
    // TODO: 从存储中获取使用统计数据
    return {
      dailyActiveTime: 0,
      weeklyActiveTime: 0,
      monthlyActiveTime: 0,
      totalLaunches: 0,
      averageSessionDuration: 0,
      featureUsage: [],
      lastActiveDate: new Date().toISOString().split('T')[0],
      streakDays: 0
    };
  }

  private async calculateContactsGrowth(months: number): Promise<{ period: string; count: number; change: number }[]> {
    // TODO: 实现联系人增长趋势计算
    return [];
  }

  private async calculateGreetingsGrowth(months: number): Promise<{ period: string; count: number; change: number }[]> {
    // TODO: 实现祝福语增长趋势计算
    return [];
  }

  private async calculateUsageGrowth(months: number): Promise<{ period: string; sessions: number; change: number }[]> {
    // TODO: 实现使用量增长趋势计算
    return [];
  }

  private async calculateMonthlyActivity(months: number): Promise<{ month: string; activities: number }[]> {
    // TODO: 实现月度活动统计
    return [];
  }

  private formatUsageReport(stats: StatisticsData, period: string): string {
    // TODO: 实现使用报告格式化
    return `使用报告 - ${period}`;
  }

  private convertToCSV(stats: StatisticsData): string {
    // TODO: 实现CSV格式转换
    return 'CSV data';
  }

  private async loadStoredEvents(): Promise<void> {
    // TODO: 从本地存储加载历史事件
  }

  private startPeriodicSave(): void {
    // 每5分钟保存一次数据
    setInterval(async () => {
      await this.saveUsageData();
    }, 5 * 60 * 1000);
  }

  private async saveUsageData(): Promise<void> {
    try {
      const key = `${StorageConstants.SYNC_STATISTICS_KEY}_${new Date().toISOString().split('T')[0]}`;
      const data = {
        events: this.usageEvents,
        sessionId: this.currentSessionId,
        sessionDuration: Date.now() - this.sessionStartTime,
        timestamp: new Date().toISOString()
      };
      
      await this.preferencesService.setString(key, JSON.stringify(data));
      
      // 清理旧数据，只保留最近30天
      this.usageEvents = [];
      
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to save usage data: ${error}`);
    }
  }

  /**
   * 结束当前会话
   */
  endCurrentSession(): void {
    this.trackEvent('app_close', {
      sessionDuration: Date.now() - this.sessionStartTime
    });
    
    this.saveUsageData();
  }
}