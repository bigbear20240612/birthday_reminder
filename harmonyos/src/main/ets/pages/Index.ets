/**
 * 应用主页面
 * 包含底部导航栏和主要功能入口
 */

import { appRouter, RoutePaths } from '../common/router/AppRouter';
import { ContactService } from '../services/data/ContactService';
import { SettingsService } from '../services/settings/SettingsService';
import { Contact } from '../common/types/ContactTypes';
import { ThemeSettings } from '../common/types/SettingsTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';

@Entry
@Component
struct Index {
  @State currentTabIndex: number = 0;
  @State todayBirthdays: Contact[] = [];
  @State upcomingBirthdays: Contact[] = [];
  @State themeSettings: ThemeSettings | null = null;
  
  // 服务实例
  private contactService = ContactService.getInstance();
  private settingsService = SettingsService.getInstance();
  
  /**
   * 页面生命周期 - 页面即将出现
   */
  aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Index page aboutToAppear');
    this.initializePage();
  }
  
  /**
   * 页面生命周期 - 页面即将消失
   */
  aboutToDisappear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Index page aboutToDisappear');
  }
  
  /**
   * 初始化页面数据
   */
  private async initializePage(): Promise<void> {
    try {
      // 加载主题设置
      await this.loadThemeSettings();
      
      // 加载生日数据
      await this.loadBirthdayData();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize page: ${error}`);
    }
  }
  
  /**
   * 加载主题设置
   */
  private async loadThemeSettings(): Promise<void> {
    try {
      this.themeSettings = await this.settingsService.getThemeSettings();
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load theme settings: ${error}`);
    }
  }
  
  /**
   * 加载生日数据
   */
  private async loadBirthdayData(): Promise<void> {
    try {
      // 获取今日生日
      this.todayBirthdays = await this.contactService.getTodayBirthdayContacts();
      
      // 获取即将到来的生日
      this.upcomingBirthdays = await this.contactService.getUpcomingBirthdayContacts(7);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load birthday data: ${error}`);
    }
  }
  
  /**
   * Tab页面切换处理
   * @param index 选中的Tab索引
   */
  private onTabChange(index: number): void {
    this.currentTabIndex = index;
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Tab changed to: ${index}`);
  }
  
  /**
   * 构建页面UI
   */
  build() {
    Column() {
      // 主内容区域
      this.buildMainContent()
      
      // 底部导航栏
      this.buildBottomNavigation()
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.themeSettings?.mode === 'dark' ? '#1a1a1a' : '#f5f5f5')
  }
  
  /**
   * 构建主内容区域
   */
  @Builder
  buildMainContent() {
    Scroll() {
      Column({ space: 16 }) {
        // 根据当前Tab显示不同内容
        if (this.currentTabIndex === 0) {
          this.buildHomeContent()
        } else if (this.currentTabIndex === 1) {
          this.buildContactsContent()
        } else if (this.currentTabIndex === 2) {
          this.buildCalendarContent()
        } else if (this.currentTabIndex === 3) {
          this.buildGreetingsContent()
        } else if (this.currentTabIndex === 4) {
          this.buildSettingsContent()
        }
      }
      .padding(16)
    }
    .layoutWeight(1)
    .scrollBar(BarState.Off)
  }
  
  /**
   * 构建首页内容
   */
  @Builder
  buildHomeContent() {
    Column({ space: 16 }) {
      // 欢迎横幅
      this.buildWelcomeBanner()
      
      // 今日生日
      this.buildTodayBirthdays()
      
      // 即将到来的生日
      this.buildUpcomingBirthdays()
      
      // 快捷操作
      this.buildQuickActions()
    }
    .width('100%')
  }
  
  /**
   * 构建欢迎横幅
   */
  @Builder
  buildWelcomeBanner() {
    Row() {
      Column({ space: 8 }) {
        Text('生日提醒')
          .fontSize(24)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        
        Text(`今天是${new Date().toLocaleDateString()}`)
          .fontSize(14)
          .fontColor('#666666')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      
      Image($r('app.media.ic_birthday'))
        .width(48)
        .height(48)
        .objectFit(ImageFit.Contain)
    }
    .width('100%')
    .padding(20)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }
  
  /**
   * 构建今日生日模块
   */
  @Builder
  buildTodayBirthdays() {
    Column({ space: 12 }) {
      Row() {
        Text('今日生日')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        Text(`${this.todayBirthdays.length}人`)
          .fontSize(14)
          .fontColor('#ff6b6b')
      }
      .width('100%')
      
      if (this.todayBirthdays.length > 0) {
        ForEach(this.todayBirthdays, (contact: Contact) => {
          this.buildBirthdayCard(contact, true)
        })
      } else {
        Text('今天没有人过生日')
          .fontSize(14)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(20)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }
  
  /**
   * 构建即将到来的生日模块
   */
  @Builder
  buildUpcomingBirthdays() {
    Column({ space: 12 }) {
      Row() {
        Text('即将到来')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
          .layoutWeight(1)
        
        Text('查看更多')
          .fontSize(14)
          .fontColor('#007AFF')
          .onClick(() => {
            appRouter.goCalendar();
          })
      }
      .width('100%')
      
      if (this.upcomingBirthdays.length > 0) {
        ForEach(this.upcomingBirthdays.slice(0, 5), (contact: Contact) => {
          this.buildBirthdayCard(contact, false)
        })
      } else {
        Text('近期没有生日')
          .fontSize(14)
          .fontColor('#999999')
          .textAlign(TextAlign.Center)
          .width('100%')
          .padding(20)
      }
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }
  
  /**
   * 构建生日卡片
   */
  @Builder
  buildBirthdayCard(contact: Contact, isToday: boolean) {
    Row({ space: 12 }) {
      // 头像
      Image(contact.avatar || $r('app.media.ic_avatar_default'))
        .width(40)
        .height(40)
        .borderRadius(20)
        .objectFit(ImageFit.Cover)
      
      // 信息
      Column({ space: 4 }) {
        Text(contact.name)
          .fontSize(16)
          .fontWeight(FontWeight.Medium)
          .fontColor('#333333')
        
        Text(isToday ? '今天生日' : `${contact.birthday.daysUntilBirthday}天后`)
          .fontSize(12)
          .fontColor(isToday ? '#ff6b6b' : '#666666')
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)
      
      // 年龄
      Text(`${contact.birthday.age}岁`)
        .fontSize(14)
        .fontColor('#999999')
      
      // 操作按钮
      Button(isToday ? '发祝福' : '提醒')
        .type(ButtonType.Capsule)
        .fontSize(12)
        .backgroundColor(isToday ? '#ff6b6b' : '#007AFF')
        .width(60)
        .height(28)
        .onClick(() => {
          if (isToday) {
            appRouter.goGreetingSend(contact.id);
          } else {
            // TODO: 设置提醒
          }
        })
    }
    .width('100%')
    .padding(12)
    .backgroundColor('#f8f9fa')
    .borderRadius(8)
    .onClick(() => {
      appRouter.goContactDetail(contact.id);
    })
  }
  
  /**
   * 构建快捷操作
   */
  @Builder
  buildQuickActions() {
    Column({ space: 16 }) {
      Text('快捷操作')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)
      
      Row({ space: 16 }) {
        this.buildQuickActionItem('添加联系人', $r('app.media.ic_add'), () => {
          appRouter.goContactEdit();
        })
        
        this.buildQuickActionItem('导入联系人', $r('app.media.ic_import'), () => {
          appRouter.push(RoutePaths.CONTACT_IMPORT);
        })
        
        this.buildQuickActionItem('统计分析', $r('app.media.ic_statistics'), () => {
          appRouter.goStatistics();
        })
        
        this.buildQuickActionItem('搜索', $r('app.media.ic_search'), () => {
          appRouter.goSearch();
        })
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#ffffff')
    .borderRadius(12)
    .shadow({
      radius: 8,
      color: 'rgba(0,0,0,0.1)',
      offsetX: 0,
      offsetY: 2
    })
  }
  
  /**
   * 构建快捷操作项
   */
  @Builder
  buildQuickActionItem(title: string, icon: Resource, onClick: () => void) {
    Column({ space: 8 }) {
      Image(icon)
        .width(32)
        .height(32)
        .objectFit(ImageFit.Contain)
      
      Text(title)
        .fontSize(12)
        .fontColor('#666666')
        .textAlign(TextAlign.Center)
    }
    .width(60)
    .padding(8)
    .borderRadius(8)
    .backgroundColor('#f8f9fa')
    .onClick(onClick)
  }
  
  /**
   * 构建联系人内容占位符
   */
  @Builder
  buildContactsContent() {
    Text('联系人页面')
      .fontSize(18)
      .fontColor('#333333')
      .textAlign(TextAlign.Center)
      .width('100%')
      .height('100%')
  }
  
  /**
   * 构建日历内容占位符
   */
  @Builder
  buildCalendarContent() {
    Text('日历页面')
      .fontSize(18)
      .fontColor('#333333')
      .textAlign(TextAlign.Center)
      .width('100%')
      .height('100%')
  }
  
  /**
   * 构建祝福语内容占位符
   */
  @Builder
  buildGreetingsContent() {
    Text('祝福语页面')
      .fontSize(18)
      .fontColor('#333333')
      .textAlign(TextAlign.Center)
      .width('100%')
      .height('100%')
  }
  
  /**
   * 构建设置内容占位符
   */
  @Builder
  buildSettingsContent() {
    Text('设置页面')
      .fontSize(18)
      .fontColor('#333333')
      .textAlign(TextAlign.Center)
      .width('100%')
      .height('100%')
  }
  
  /**
   * 构建底部导航栏
   */
  @Builder
  buildBottomNavigation() {
    Tabs({ index: this.currentTabIndex }) {
      TabContent() {
        // 首页内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('首页', $r('app.media.ic_home'), 0))
      
      TabContent() {
        // 联系人内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('联系人', $r('app.media.ic_contacts'), 1))
      
      TabContent() {
        // 日历内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('日历', $r('app.media.ic_calendar'), 2))
      
      TabContent() {
        // 祝福语内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('祝福语', $r('app.media.ic_greetings'), 3))
      
      TabContent() {
        // 设置内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('设置', $r('app.media.ic_settings'), 4))
    }
    .onChange((index: number) => {
      this.onTabChange(index);
    })
    .barPosition(BarPosition.End)
    .barBackgroundColor('#ffffff')
    .barHeight(60)
  }
  
  /**
   * 构建Tab栏项
   */
  @Builder
  buildTabBarItem(title: string, icon: Resource, index: number) {
    Column({ space: 4 }) {
      Image(icon)
        .width(24)
        .height(24)
        .objectFit(ImageFit.Contain)
        .fillColor(this.currentTabIndex === index ? '#007AFF' : '#999999')
      
      Text(title)
        .fontSize(10)
        .fontColor(this.currentTabIndex === index ? '#007AFF' : '#999999')
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }
}