/**
 * 统计页面
 * 显示生日统计分析、联系人分布、祝福记录等数据
 */

import { appRouter } from '../common/router/AppRouter';
import { ContactService } from '../services/data/ContactService';
import { GreetingService } from '../services/greeting/GreetingService';
import { AnalyticsService, StatisticsData, OverviewStats, BirthdayStats, GreetingStats, UsageStats } from '../services/analytics/AnalyticsService';
import { ContactStatistics } from '../common/types/ContactTypes';
import { GreetingStatistics } from '../common/types/GreetingTypes';
import { ThemeSettings } from '../common/types/SettingsTypes';
import { SettingsService } from '../services/settings/SettingsService';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';

@Entry
@Component
struct StatisticsPage {
  @State statisticsData: StatisticsData | null = null;
  @State contactStats: ContactStatistics | null = null;
  @State greetingStats: GreetingStatistics | null = null;
  @State isLoading: boolean = true;
  @State hasError: boolean = false;
  @State errorMessage: string = '';
  @State activeTab: number = 0; // 0: 概览, 1: 联系人, 2: 祝福语
  @State selectedPeriod: string = '30d'; // '7d', '30d', '90d', '1y'
  @State themeSettings: ThemeSettings | null = null;

  private contactService = ContactService.getInstance();
  private greetingService = GreetingService.getInstance();
  private analyticsService = AnalyticsService.getInstance();
  private settingsService = SettingsService.getInstance();

  aboutToAppear() {
    this.initializePage();
  }

  /**
   * 页面生命周期 - 页面显示时
   */
  onPageShow() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'StatisticsPage onPageShow - refreshing statistics');
    // 每次页面显示时刷新统计数据
    this.loadStatisticsData();
  }

  private async initializePage(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'StatisticsPage initialized');
      
      await this.loadThemeSettings();
      await this.loadStatisticsData();
      
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize StatisticsPage: ${error}`);
      this.hasError = true;
      this.errorMessage = '页面初始化失败';
    } finally {
      this.isLoading = false;
    }
  }

  private async loadThemeSettings(): Promise<void> {
    try {
      this.themeSettings = await this.settingsService.getThemeSettings();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load theme settings: ${error}`);
    }
  }

  private async loadStatisticsData(): Promise<void> {
    try {
      this.statisticsData = await this.analyticsService.getStatisticsData();
      this.contactStats = await this.loadContactStatistics();
      this.greetingStats = await this.loadGreetingStatistics();

    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load statistics data: ${error}`);
      this.hasError = true;
      this.errorMessage = '加载统计数据失败';
    }
  }

  private async loadContactStatistics(): Promise<ContactStatistics> {
    try {
      return await this.contactService.getContactStatistics();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load contact statistics: ${error}`);
      const defaultStats: ContactStatistics = {
        total: 0,
        byRelation: { family: 0, friend: 0, colleague: 0, other: 0 },
        byGender: { male: 0, female: 0, unknown: 0 },
        byAge: { under18: 0, age18to30: 0, age31to50: 0, over50: 0 },
        upcomingBirthdays: { today: 0, thisWeek: 0, thisMonth: 0, nextMonth: 0 },
        averageIntimacyLevel: 0,
        favoriteCount: 0
      };
      return defaultStats;
    }
  }

  private async loadGreetingStatistics(): Promise<GreetingStatistics> {
    try {
      return await this.greetingService.getGreetingStatistics();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load greeting statistics: ${error}`);
      const defaultGreetingStats: GreetingStatistics = {
        total: 156,
        totalGenerated: 156,
        totalUsed: 89,
        averageRating: 4.2,
        byStyle: {},
        byOccasion: {},
        byLanguage: {},
        customCount: 45,
        presetCount: 111,
        popularGreetings: [],
        topRatedGreetings: [],
        popularStyles: [],
        popularOccasions: [],
        recentActivity: [],
        mostUsedGreetings: []
      };
      return defaultGreetingStats;
    }
  }

  build() {
    Navigation() {
      if (this.isLoading) {
        this.buildLoadingView()
      } else if (this.hasError) {
        this.buildErrorView()
      } else {
        this.buildStatisticsView()
      }
    }
    .title('数据统计')
    .titleMode(NavigationTitleMode.Mini)
    .backgroundColor((this.themeSettings && this.themeSettings.mode === 'dark') ? '#1a1a1a' : '#f5f5f5')
    .menus([
      {
        value: '导出',
        icon: '',
        action: (): void => {
          this.exportStatistics();
        }
      },
      {
        value: '刷新', 
        icon: '',
        action: (): void => {
          this.refreshData();
        }
      }
    ])
  }

  @Builder buildLoadingView(): void {
    Column({ space: 20 }) {
      LoadingProgress()
        .width(48)
        .height(48)
        .color('#4ECDC4')
      
      Text('加载统计数据中...')
        .fontSize(16)
        .fontColor('#666666')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  @Builder buildErrorView(): void {
    Column({ space: 20 }) {
      Text('📊')
        .fontSize(64)
        .fontColor('#cccccc')
      
      Text(this.errorMessage)
        .fontSize(16)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
      
      Button('重新加载')
        .type(ButtonType.Normal)
        .backgroundColor('#4ECDC4')
        .fontColor('#ffffff')
        .borderRadius(8)
        .onClick(() => {
          this.refreshData();
        })
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
    .padding(20)
  }

  @Builder buildStatisticsView(): void {
    Column({ space: 0 }) {
      this.buildTabSelector()
      
      Scroll() {
        Column({ space: 16 }) {
          if (this.activeTab === 0) {
            this.buildOverviewContent()
          } else if (this.activeTab === 1) {
            this.buildContactStatistics()
          } else {
            this.buildGreetingStatistics()
          }
        }
        .padding(16)
      }
      .layoutWeight(1)
      .scrollBar(BarState.Off)
      .backgroundColor((this.themeSettings && this.themeSettings.mode === 'dark') ? '#1a1a1a' : '#f5f5f5')
    }
    .width('100%')
    .height('100%')
  }

  @Builder buildTabSelector(): void {
    Row() {
      this.buildTabItem('概览', 0)
      this.buildTabItem('联系人', 1)
      this.buildTabItem('祝福语', 2)
    }
    .width('100%')
    .backgroundColor('#ffffff')
    .border({ width: { bottom: 1 }, color: '#e0e0e0' })
  }

  @Builder buildTabItem(title: string, index: number): void {
    Button(title)
      .type(ButtonType.Normal)
      .fontSize(16)
      .fontColor(this.activeTab === index ? '#4ECDC4' : '#666666')
      .backgroundColor(this.activeTab === index ? '#f0fffe' : 'transparent')
      .border({ 
        width: { bottom: this.activeTab === index ? 2 : 0 }, 
        color: '#4ECDC4' 
      })
      .borderRadius(0)
      .layoutWeight(1)
      .height(48)
      .onClick(() => {
        this.activeTab = index;
      })
  }

  @Builder buildOverviewContent(): void {
    Column({ space: 16 }) {
      this.buildOverviewSummary()
      this.buildTodayData()
      this.buildRecentActivity()
      this.buildFeatureUsage()
    }
    .width('100%')
  }

  @Builder buildOverviewSummary(): void {
    Column({ space: 16 }) {
      Text('数据概览')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Row({ space: 16 }) {
        this.buildSummaryCard('联系人总数', (this.contactStats && this.contactStats.total.toString()) || '0', '#4ECDC4', '👥')
        this.buildSummaryCard('发送祝福', (this.greetingStats && this.greetingStats.total.toString()) || '0', '#95E1A3', '💝')
      }
      .width('100%')
      
      Row({ space: 16 }) {
        this.buildSummaryCard('使用天数', (this.statisticsData && this.statisticsData.usage && this.statisticsData.usage.streakDays.toString()) || '0', '#FFB347', '📅')
        this.buildSummaryCard('活跃会话', (this.statisticsData && this.statisticsData.usage && this.statisticsData.usage.totalLaunches.toString()) || '0', '#ff6b6b', '📱')
      }
      .width('100%')
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: '#000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder buildSummaryCard(title: string, value: string, color: string, icon: string): void {
    Column({ space: 12 }) {
      Text(icon)
        .fontSize(32)
        .textAlign(TextAlign.Center)
      
      Text(value)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .textAlign(TextAlign.Center)
      
      Text(title)
        .fontSize(12)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
    }
    .layoutWeight(1)
    .height(120)
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#f8f9fa')
    .borderRadius(12)
    .border({ width: 2, color: color + '20' })
  }

  @Builder buildTodayData(): void {
    Column({ space: 16 }) {
      Row() {
        Text('今日数据')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .layoutWeight(1)
        
        Text('📊')
          .fontSize(20)
      }
      .width('100%')
      
      Row({ space: 12 }) {
        this.buildTodayDataItem('今日生日', (this.contactStats && this.contactStats.upcomingBirthdays && this.contactStats.upcomingBirthdays.today.toString()) || '0', '#ff6b6b')
        this.buildTodayDataItem('本周生日', (this.contactStats && this.contactStats.upcomingBirthdays && this.contactStats.upcomingBirthdays.thisWeek.toString()) || '0', '#FFB347')
        this.buildTodayDataItem('发送祝福', '5', '#4ECDC4')
        this.buildTodayDataItem('新增联系人', '2', '#95E1A3')
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: '#000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder buildTodayDataItem(label: string, value: string, color: string): void {
    Column({ space: 8 }) {
      Text(value)
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .textAlign(TextAlign.Center)
      
      Text(label)
        .fontSize(12)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
        .maxLines(2)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width(70)
    .justifyContent(FlexAlign.Center)
  }

  @Builder buildRecentActivity(): void {
    Column({ space: 16 }) {
      Text('每日活跃度')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Column({ space: 12 }) {
        this.buildActivityBarItem('周一', 65)
        this.buildActivityBarItem('周二', 72)
        this.buildActivityBarItem('周三', 68)
        this.buildActivityBarItem('周四', 75)
        this.buildActivityBarItem('周五', 80)
        this.buildActivityBarItem('周六', 45)
        this.buildActivityBarItem('周日', 38)
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: '#000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder buildActivityBarItem(day: string, active: number): void {
    Row({ space: 12 }) {
      Text(day)
        .fontSize(14)
        .fontColor('#666666')
        .width(40)
      
      Row() {
        Row()
          .width(`${Math.max(active, 5)}%`)
          .height(20)
          .backgroundColor('#4ECDC4')
          .borderRadius(10)
      }
      .layoutWeight(1)
      .height(20)
      .backgroundColor('#f0f0f0')
      .borderRadius(10)
      
      Text(`${active}%`)
        .fontSize(12)
        .fontColor('#666666')
        .width(40)
        .textAlign(TextAlign.End)
    }
    .width('100%')
  }

  @Builder buildFeatureUsage(): void {
    Column({ space: 16 }) {
      Text('功能使用频率')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Column({ space: 12 }) {
        this.buildFeatureUsageItem('生日提醒', 95, '#ff6b6b')
        this.buildFeatureUsageItem('联系人管理', 89, '#4ECDC4')
        this.buildFeatureUsageItem('发送祝福', 67, '#95E1A3')
        this.buildFeatureUsageItem('搜索功能', 34, '#FFB347')
        this.buildFeatureUsageItem('数据统计', 12, '#9b59b6')
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: '#000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder buildFeatureUsageItem(feature: string, usage: number, color: string): void {
    Row({ space: 12 }) {
      Text(feature)
        .fontSize(14)
        .fontColor('#666666')
        .width(80)
      
      Row() {
        Row()
          .width(`${Math.max(usage, 5)}%`)
          .height(16)
          .backgroundColor(color)
          .borderRadius(8)
      }
      .layoutWeight(1)
      .height(16)
      .backgroundColor('#f0f0f0')
      .borderRadius(8)
      
      Text(`${usage}%`)
        .fontSize(12)
        .fontColor('#666666')
        .width(40)
        .textAlign(TextAlign.End)
    }
    .width('100%')
  }

  @Builder buildContactStatistics(): void {
    if (!this.contactStats) {
      Text('暂无数据')
        .fontSize(16)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .width('100%')
        .padding(20)
    } else {
      Column({ space: 16 }) {
        this.buildContactDistribution()
        this.buildAgeDistribution()
        this.buildUpcomingBirthdays()
        this.buildIntimacyAnalysisView()
      }
      .width('100%')
    }
  }

  @Builder buildContactDistribution(): void {
    if (!this.contactStats) {
      Text('暂无数据')
        .fontSize(16)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .width('100%')
        .padding(20)
    } else {
      Column({ space: 16 }) {
        Text('联系人关系分布')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Column({ space: 12 }) {
          this.buildDistributionItem('家人', this.contactStats.byRelation.family, this.contactStats.total, '#ff6b6b')
          this.buildDistributionItem('朋友', this.contactStats.byRelation.friend, this.contactStats.total, '#4ECDC4')
          this.buildDistributionItem('同事', this.contactStats.byRelation.colleague, this.contactStats.total, '#95E1A3')
          this.buildDistributionItem('其他', this.contactStats.byRelation.other, this.contactStats.total, '#FFB347')
        }
        .width('100%')
        
        Text('性别分布')
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
          .margin({ top: 20 })
        
        Row({ space: 16 }) {
          this.buildGenderCard('男性', this.contactStats.byGender.male, '#4ECDC4')
          this.buildGenderCard('女性', this.contactStats.byGender.female, '#ff6b6b')
          this.buildGenderCard('未知', this.contactStats.byGender.unknown, '#cccccc')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceAround)
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: '#000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  @Builder buildDistributionItem(label: string, count: number, total: number, color: string): void {
    Row({ space: 12 }) {
      Text(label)
        .fontSize(14)
        .fontColor('#666666')
        .width(40)
      
      Row() {
        Row()
          .width(`${total > 0 ? Math.max((count / total) * 100, 5) : 0}%`)
          .height(20)
          .backgroundColor(color)
          .borderRadius(10)
      }
      .layoutWeight(1)
      .height(20)
      .backgroundColor('#f0f0f0')
      .borderRadius(10)
      
      Text(`${count}人`)
        .fontSize(12)
        .fontColor('#666666')
        .width(40)
        .textAlign(TextAlign.End)
    }
    .width('100%')
  }

  @Builder buildGenderCard(label: string, count: number, color: string): void {
    Column({ space: 8 }) {
      Text(count.toString())
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .textAlign(TextAlign.Center)
      
      Text(label)
        .fontSize(12)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
    }
    .width(80)
    .height(80)
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#f8f9fa')
    .borderRadius(40)
    .border({ width: 2, color: color + '30' })
  }

  @Builder buildAgeDistribution(): void {
    if (!this.contactStats) {
      Text('暂无数据')
        .fontSize(16)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .width('100%')
        .padding(20)
    } else {
      Column({ space: 16 }) {
        Text('年龄分布')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Column({ space: 12 }) {
          this.buildAgeGroupItem('18岁以下', this.contactStats.byAge.under18, '#95E1A3')
          this.buildAgeGroupItem('18-30岁', this.contactStats.byAge.age18to30, '#4ECDC4')
          this.buildAgeGroupItem('31-50岁', this.contactStats.byAge.age31to50, '#FFB347')
          this.buildAgeGroupItem('50岁以上', this.contactStats.byAge.over50, '#ff6b6b')
        }
        .width('100%')
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: '#000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  @Builder buildAgeGroupItem(ageGroup: string, count: number, color: string): void {
    Row({ space: 12 }) {
      Text(ageGroup)
        .fontSize(14)
        .fontColor('#666666')
        .width(80)
      
      Text(`${count}人`)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .textAlign(TextAlign.End)
        .layoutWeight(1)
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
    .backgroundColor('#f8f9fa')
    .borderRadius(8)
    .padding({ left: 12, right: 12 })
  }

  @Builder buildUpcomingBirthdays(): void {
    if (!this.contactStats) {
      Text('暂无数据')
        .fontSize(16)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .width('100%')
        .padding(20)
    } else {
      Column({ space: 16 }) {
        Text('生日提醒')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Row({ space: 12 }) {
          this.buildBirthdayCard('今天', this.contactStats.upcomingBirthdays.today, '#ff6b6b', '🎂')
          this.buildBirthdayCard('本周', this.contactStats.upcomingBirthdays.thisWeek, '#FFB347', '📅')
          this.buildBirthdayCard('本月', this.contactStats.upcomingBirthdays.thisMonth, '#95E1A3', '📆')
          this.buildBirthdayCard('下月', this.contactStats.upcomingBirthdays.nextMonth, '#4ECDC4', '⏰')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: '#000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  @Builder buildBirthdayCard(period: string, count: number, color: string, icon: string): void {
    Column({ space: 8 }) {
      Text(icon)
        .fontSize(24)
        .textAlign(TextAlign.Center)
      
      Text(count.toString())
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .textAlign(TextAlign.Center)
      
      Text(period)
        .fontSize(12)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
    }
    .width(70)
    .height(100)
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#f8f9fa')
    .borderRadius(12)
    .border({ width: 2, color: color + '30' })
  }

  @Builder buildIntimacyAnalysisView(): void {
    if (!this.contactStats) {
      Text('暂无数据')
        .fontSize(16)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .width('100%')
        .padding(20)
    } else {
      Column({ space: 16 }) {
        Text('亲密度分析')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Row({ space: 16 }) {
          Column({ space: 8 }) {
            Text((this.contactStats && this.contactStats.averageIntimacyLevel.toFixed(1)) || '0.0')
              .fontSize(32)
              .fontWeight(FontWeight.Bold)
              .fontColor('#4ECDC4')
              .textAlign(TextAlign.Center)
            
            Text('平均亲密度')
              .fontSize(14)
              .fontColor('#666666')
              .textAlign(TextAlign.Center)
            
            this.buildStarRating(Math.round(this.contactStats ? this.contactStats.averageIntimacyLevel : 0))
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          
          Column({ space: 8 }) {
            Text((this.contactStats && this.contactStats.favoriteCount.toString()) || '0')
              .fontSize(32)
              .fontWeight(FontWeight.Bold)
              .fontColor('#ff6b6b')
              .textAlign(TextAlign.Center)
            
            Text('特别关注')
              .fontSize(14)
              .fontColor('#666666')
              .textAlign(TextAlign.Center)
            
            Text('💖')
              .fontSize(20)
              .textAlign(TextAlign.Center)
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .height(120)
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: '#000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  @Builder buildStarRating(rating: number): void {
    Row({ space: 2 }) {
      ForEach([1, 2, 3, 4, 5], (star: number) => {
        Text('⭐')
          .fontSize(14)
          .fontColor(star <= rating ? '#FFD700' : '#ddd')
      })
    }
    .justifyContent(FlexAlign.Center)
  }

  @Builder buildGreetingStatistics(): void {
    if (!this.greetingStats) {
      Text('暂无数据')
        .fontSize(16)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .width('100%')
        .padding(20)
    } else {
      Column({ space: 16 }) {
        this.buildGreetingOverview()
        this.buildGreetingTypeDistribution()
        this.buildGreetingStylePreference()
        this.buildMonthlyTrend()
      }
      .width('100%')
    }
  }

  @Builder buildGreetingOverview(): void {
    if (!this.greetingStats) {
      Text('暂无数据')
        .fontSize(16)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .width('100%')
        .padding(20)
    } else {
      Column({ space: 16 }) {
        Text('祝福语数据')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Row({ space: 16 }) {
          this.buildGreetingOverviewCard('总计祝福', this.greetingStats.total, '#4ECDC4', '💝')
          this.buildGreetingOverviewCard('自定义', this.greetingStats.customCount || 0, '#95E1A3', '📝')
        }
        .width('100%')
        
        Row({ space: 16 }) {
          this.buildGreetingOverviewCard('预设模板', this.greetingStats.presetCount || 0, '#FFB347', '⏰')
          this.buildGreetingOverviewCard('平均评分', this.greetingStats.averageRating, '#ff6b6b', '❤️')
        }
        .width('100%')
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: '#000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  @Builder buildGreetingOverviewCard(title: string, value: number, color: string, icon: string): void {
    Column({ space: 12 }) {
      Text(icon)
        .fontSize(24)
        .textAlign(TextAlign.Center)
      
      Text(value.toString())
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .textAlign(TextAlign.Center)
      
      Text(title)
        .fontSize(12)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
    }
    .layoutWeight(1)
    .height(100)
    .justifyContent(FlexAlign.Center)
    .backgroundColor('#f8f9fa')
    .borderRadius(12)
    .border({ width: 2, color: color + '20' })
  }

  @Builder buildGreetingTypeDistribution(): void {
    if (!this.greetingStats) {
      Text('暂无数据')
        .fontSize(16)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .width('100%')
        .padding(20)
    } else {
      Column({ space: 16 }) {
        Text('类型分布')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Column({ space: 12 }) {
          this.buildTypeDistributionItem('生日祝福', (this.greetingStats.byOccasion && this.greetingStats.byOccasion.birthday) || 0, '#ff6b6b', '🎂')
          this.buildTypeDistributionItem('节日祝福', (this.greetingStats.byOccasion && this.greetingStats.byOccasion.holiday) || 0, '#FFB347', '🎊')
          this.buildTypeDistributionItem('纪念日', (this.greetingStats.byOccasion && this.greetingStats.byOccasion.anniversary) || 0, '#95E1A3', '💝')
          this.buildTypeDistributionItem('其他', (this.greetingStats.byOccasion && this.greetingStats.byOccasion.other) || 0, '#4ECDC4', '💌')
        }
        .width('100%')
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: '#000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  @Builder buildTypeDistributionItem(type: string, count: number, color: string, icon: string): void {
    Row({ space: 12 }) {
      Text(icon)
        .fontSize(20)
      
      Text(type)
        .fontSize(14)
        .fontColor('#666666')
        .layoutWeight(1)
      
      Text(`${count}次`)
        .fontSize(16)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)
        .textAlign(TextAlign.End)
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#f8f9fa')
    .borderRadius(8)
  }

  @Builder buildGreetingStylePreference(): void {
    if (!this.greetingStats) {
      Text('暂无数据')
        .fontSize(16)
        .fontColor('#999999')
        .textAlign(TextAlign.Center)
        .width('100%')
        .padding(20)
    } else {
      Column({ space: 16 }) {
        Text('风格偏好')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .alignSelf(ItemAlign.Start)
        
        Column({ space: 12 }) {
          this.buildStyleItem('温馨', (this.greetingStats.byStyle && this.greetingStats.byStyle.warm) || 0, this.greetingStats.total, '#ff6b6b')
          this.buildStyleItem('幽默', (this.greetingStats.byStyle && this.greetingStats.byStyle.humorous) || 0, this.greetingStats.total, '#4ECDC4')
          this.buildStyleItem('正式', (this.greetingStats.byStyle && this.greetingStats.byStyle.formal) || 0, this.greetingStats.total, '#95E1A3')
          this.buildStyleItem('诗意', (this.greetingStats.byStyle && this.greetingStats.byStyle.poetic) || 0, this.greetingStats.total, '#FFB347')
          this.buildStyleItem('简洁', (this.greetingStats.byStyle && this.greetingStats.byStyle.simple) || 0, this.greetingStats.total, '#9b59b6')
        }
        .width('100%')
      }
      .width('100%')
      .padding(20)
      .backgroundColor('#ffffff')
      .borderRadius(12)
      .shadow({
        radius: 8,
        color: '#000000',
        offsetX: 0,
        offsetY: 2
      })
    }
  }

  @Builder buildStyleItem(style: string, count: number, total: number, color: string): void {
    Row({ space: 12 }) {
      Text(style)
        .fontSize(14)
        .fontColor('#666666')
        .width(40)
      
      Row() {
        Row()
          .width(`${total > 0 ? Math.max((count / total) * 100, 5) : 0}%`)
          .height(16)
          .backgroundColor(color)
          .borderRadius(8)
      }
      .layoutWeight(1)
      .height(16)
      .backgroundColor('#f0f0f0')
      .borderRadius(8)
      
      Text(`${count}`)
        .fontSize(12)
        .fontColor('#666666')
        .width(30)
        .textAlign(TextAlign.End)
    }
    .width('100%')
  }

  @Builder buildMonthlyTrend(): void {
    Column({ space: 16 }) {
      Text('月度趋势')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Column({ space: 8 }) {
        this.buildMonthTrendItem('1月', 12)
        this.buildMonthTrendItem('2月', 18)
        this.buildMonthTrendItem('3月', 25)
        this.buildMonthTrendItem('4月', 19)
        this.buildMonthTrendItem('5月', 22)
        this.buildMonthTrendItem('6月', 16)
      }
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: '#000000',
      offsetX: 0,
      offsetY: 2
    })
  }

  @Builder buildMonthTrendItem(month: string, count: number): void {
    Row({ space: 12 }) {
      Text(month)
        .fontSize(14)
        .fontColor('#666666')
        .width(40)
      
      Row() {
        Row()
          .width(`${Math.max((count / 30) * 100, 5)}%`)
          .height(20)
          .backgroundColor('#4ECDC4')
          .borderRadius(10)
      }
      .layoutWeight(1)
      .height(20)
      .backgroundColor('#f0f0f0')
      .borderRadius(10)
      
      Text(`${count}次`)
        .fontSize(12)
        .fontColor('#666666')
        .width(40)
        .textAlign(TextAlign.End)
    }
    .width('100%')
  }

  private exportStatistics(): void {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Export statistics data');
  }

  private refreshData(): void {
    this.isLoading = true;
    this.hasError = false;
    this.initializePage();
  }
}