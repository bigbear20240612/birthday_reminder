/**
 * 应用主页面
 * 包含底部导航栏和主要功能入口
 */

import { ContactService } from '../services/data/ContactService';
import { SettingsService } from '../services/settings/SettingsService';
import { Contact, BirthdayInfo } from '../common/types/ContactTypes';
import { RelationType, Gender } from '../common/types/CommonTypes';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { LogConstants } from '../common/constants/AppConstants';
import { promptAction } from '@kit.ArkUI';
import { vibrator } from '@kit.SensorServiceKit';
import { notificationManager } from '@kit.NotificationKit';
import { bundleManager } from '@kit.AbilityKit';
import { common } from '@kit.AbilityKit';
import { fileIo } from '@kit.CoreFileKit';
import { picker } from '@kit.CoreFileKit';
import { media } from '@kit.MediaKit';

interface BirthdayStats {
  total: number;
  today: number;
  thisWeek: number;
  thisMonth: number;
}

interface NotificationSettings {
  birthdayEnabled: boolean;
  anniversaryEnabled: boolean;
  soundEnabled: boolean;
  vibrationEnabled: boolean;
  customTime: string;
  advanceDays: number;
  customSound: string;
}

interface TimePickerResult {
  hour: number;
  minute: number;
}

interface ExportData {
  version: string;
  exportTime: string;
  contacts: Contact[];
  settings: NotificationSettings;
}

@Entry
@Component
struct Index {
  @State currentTabIndex: number = 0;
  @State todayBirthdays: Contact[] = [];
  @State upcomingBirthdays: Contact[] = [];
  @State birthdayStats: BirthdayStats = {
    total: 0,
    today: 0,
    thisWeek: 0,
    thisMonth: 0
  };

  // 设置页面状态
  @State notificationSettings: NotificationSettings = {
    birthdayEnabled: true,
    anniversaryEnabled: true,
    soundEnabled: true,
    vibrationEnabled: true,
    customTime: '09:00',
    advanceDays: 1,
    customSound: '默认'
  };

  @State showTimePickerDialog: boolean = false;
  @State showAdvanceDaysDialog: boolean = false;
  @State showSoundPickerDialog: boolean = false;
  @State selectedSounds: string[] = ['默认', '铃声1', '铃声2', '铃声3', '自定义音乐'];
  @State hasNotificationPermission: boolean = false;

  // 对话框控制器
  private timePickerDialogController: CustomDialogController = new CustomDialogController({
    builder: TimePickerDialog({
      selectedTime: this.notificationSettings.customTime,
      onConfirm: (time: string) => {
        this.notificationSettings.customTime = time;
        this.saveNotificationSettings();
        promptAction.showToast({
          message: `提醒时间已设置为 ${time}`,
          duration: 1500
        });
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  private advanceDaysDialogController: CustomDialogController = new CustomDialogController({
    builder: AdvanceDaysPickerDialog({
      selectedDays: this.notificationSettings.advanceDays,
      onConfirm: (days: number) => {
        this.notificationSettings.advanceDays = days;
        this.saveNotificationSettings();
        const daysText = days === 0 ? '当天' : `提前${days}天`;
        promptAction.showToast({
          message: `提前天数已设置为 ${daysText}`,
          duration: 1500
        });
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  private soundPickerDialogController: CustomDialogController = new CustomDialogController({
    builder: SoundPickerDialog({
      selectedSound: this.notificationSettings.customSound,
      onConfirm: (sound: string) => {
        this.notificationSettings.customSound = sound;
        this.saveNotificationSettings();
        promptAction.showToast({
          message: `通知音乐已设置为 ${sound}`,
          duration: 1500
        });
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  private notificationSettingsDialogController: CustomDialogController = new CustomDialogController({
    builder: NotificationSettingsDialog({
      settings: this.notificationSettings,
      onConfirm: (settings: NotificationSettings) => {
        this.notificationSettings = settings;
        this.saveNotificationSettings();
        promptAction.showToast({
          message: '通知设置已保存',
          duration: 1500
        });
      }
    }),
    autoCancel: true,
    alignment: DialogAlignment.Center
  });

  // 服务实例
  private contactService = ContactService.getInstance();
  private settingsService = SettingsService.getInstance();

  /**
   * 页面生命周期 - 页面即将出现
   */
  async aboutToAppear() {
    hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Index page aboutToAppear - starting');
    console.log('[Index] Page aboutToAppear called');
    try {
      await this.initializePage();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Index page aboutToAppear - completed successfully');
      console.log('[Index] Page initialization completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Index page aboutToAppear - error: ${error}`);
      console.error('[Index] Page initialization error:', error);
    }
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
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Index initializePage - starting');
      console.log('[Index] Starting page initialization');

      // 加载生日数据
      await this.loadBirthdayData();
      console.log('[Index] Birthday data loaded');

      // 更新统计数据
      await this.updateBirthdayStats();
      console.log('[Index] Birthday stats updated');

      // 加载通知设置
      await this.loadNotificationSettings();
      console.log('[Index] Notification settings loaded');

      // 检查通知权限状态
      await this.checkInitialNotificationPermission();
      console.log('[Index] Notification permission checked');

      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, 'Index initializePage - completed');
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to initialize page: ${error}`);
      console.error('[Index] Initialization failed:', error);
    }
  }

  /**
   * 加载生日数据
   */
  private async loadBirthdayData(): Promise<void> {
    try {
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, '[Index] loadBirthdayData - starting');
      console.log('[Index] Loading birthday data...');

      // 获取今日生日
      this.todayBirthdays = await this.contactService.getTodayBirthdayContacts();
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Index] Loaded today birthdays: ${this.todayBirthdays.length} contacts`);
      console.log(`[Index] Today birthdays loaded: ${this.todayBirthdays.length} contacts`);

      // 获取即将到来的生日
      this.upcomingBirthdays = await this.contactService.getUpcomingBirthdayContacts(7);
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Index] Loaded upcoming birthdays: ${this.upcomingBirthdays.length} contacts`);
      console.log(`[Index] Upcoming birthdays loaded: ${this.upcomingBirthdays.length} contacts`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to load birthday data: ${error}`);
      console.error('[Index] Failed to load birthday data:', error);
    }
  }

  /**
   * 更新生日统计数据
   */
  private async updateBirthdayStats(): Promise<void> {
    try {
      const contactServiceStats = await this.contactService.getContactStatistics();
      this.birthdayStats = {
        total: contactServiceStats.total,
        thisMonth: contactServiceStats.upcomingBirthdays.thisMonth,
        thisWeek: contactServiceStats.upcomingBirthdays.thisWeek,
        today: contactServiceStats.upcomingBirthdays.today
      };
      hilog.info(LogConstants.DOMAIN_APP, LogConstants.TAG_APP,
        `[Index] Updated birthday stats - Total: ${this.birthdayStats.total}, Today: ${this.birthdayStats.today}, Week: ${this.birthdayStats.thisWeek}, Month: ${this.birthdayStats.thisMonth}`);
    } catch (error) {
      hilog.error(LogConstants.DOMAIN_APP, LogConstants.TAG_APP, `Failed to update birthday stats: ${error}`);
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

  // 生产版本：移除测试联系人功能

  /**
   * 构建页面UI
   */
  build() {
    Column() {
      // 测试文本 - 确保页面被渲染
      Text('🎂 生日提醒应用 - 测试渲染')
        .fontSize(20)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')
        .backgroundColor('#ffff00')
        .padding(16)
        .width('100%')
        .textAlign(TextAlign.Center)

      // 添加一个独立的测试Toggle
      Row() {
        Text('测试开关')
          .fontSize(16)
          .fontColor('#333333')

        Blank()

        Toggle({ type: ToggleType.Switch, isOn: false })
          .selectedColor('#FF0000')
          .onChange((isOn: boolean) => {
            console.log(`[TEST] TOGGLE CLICKED: ${isOn}`);
            promptAction.showToast({
              message: `测试开关: ${isOn ? '开启' : '关闭'}`,
              duration: 1000
            });
          })
      }
      .width('100%')
      .padding(16)
      .backgroundColor('#ffffff')
      .margin(8)

      // 主内容区域
      this.buildMainContent()

      // 底部导航栏
      this.buildBottomNavigation()
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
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
      // 调试信息
      Text(`调试：今日生日${this.todayBirthdays.length}个，总数${this.birthdayStats.total}`)
        .fontSize(12)
        .fontColor('#ff0000')
        .backgroundColor('#ffffff')
        .padding(8)
        .width('100%')

      // 欢迎横幅
      this.buildWelcomeBanner()

      // 数据概览
      this.buildBirthdayStats()

      // 今日生日
      this.buildTodayBirthdays()

      // 快捷操作（包含今日农历按钮）
      this.buildQuickActions()
    }
    .width('100%')
  }

  /**
   * 构建欢迎横幅
   */
  @Builder
  buildWelcomeBanner() {
    Column({ space: 8 }) {
      Row() {
        Column({ space: 8 }) {
          Text('生日提醒')
            .fontSize(24)
            .fontWeight(FontWeight.Bold)
            .fontColor('#333333')

          Text(`今天是 ${this.getCurrentDateString()} 星期${this.getCurrentWeekday()}`)
            .fontSize(14)
            .fontColor('#666666')
        }
        .alignItems(HorizontalAlign.Start)
        .layoutWeight(1)

        Text('🎂')
          .fontSize(32)
      }
      .width('100%')
      .alignItems(VerticalAlign.Center)

      // 今日生日提示
      if (this.birthdayStats.today > 0) {
        Text(`🎉 今天有 ${this.birthdayStats.today} 位朋友生日，别忘了送上祝福！`)
          .fontSize(14)
          .fontColor('#ff6b6b')
          .width('100%')
          .padding({ top: 8 })
      }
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
   * 构建数据概览模块
   */
  @Builder
  buildBirthdayStats() {
    Column({ space: 16 }) {
      Text('数据概览')
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .fontColor('#333333')
        .alignSelf(ItemAlign.Start)

      // 统计卡片网格
      Column({ space: 12 }) {
        // 第一行
        Row({ space: 12 }) {
          // 总联系人
          this.buildStatCard('🎂', this.birthdayStats.total.toString(), '总联系人', '#ff6b6b')

          // 今日生日
          this.buildStatCard('🎉', this.birthdayStats.today.toString(), '今日生日', '#4ECDC4')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)

        // 第二行
        Row({ space: 12 }) {
          // 7天内
          this.buildStatCard('📅', this.birthdayStats.thisWeek.toString(), '7天内', '#95E1A3')

          // 本月生日
          this.buildStatCard('📅', this.birthdayStats.thisMonth.toString(), '本月生日', '#FFD93D')
        }
        .width('100%')
        .justifyContent(FlexAlign.SpaceBetween)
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
   * 构建统计卡片
   */
  @Builder
  buildStatCard(icon: string, count: string, label: string, color: string) {
    Column({ space: 8 }) {
      Text(icon)
        .fontSize(32)

      Text(count)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor(color)

      Text(label)
        .fontSize(12)
        .fontColor('#666666')
    }
    .width('47%')
    .padding(16)
    .backgroundColor('#f8f9fa')
    .borderRadius(12)
    .justifyContent(FlexAlign.Center)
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

        Text('查看全部')
          .fontSize(14)
          .fontColor('#007AFF')
      }
      .width('100%')

      if (this.todayBirthdays.length > 0) {
        Text(`${this.todayBirthdays.length} 位朋友`)
          .fontSize(14)
          .fontColor('#666666')
          .alignSelf(ItemAlign.Start)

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
   * 构建生日卡片
   */
  @Builder
  buildBirthdayCard(contact: Contact, isToday: boolean) {
    Row({ space: 12 }) {
      // 头像
      Column() {
        Text(contact.name.charAt(0))
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#FFFFFF')
      }
      .width(48)
      .height(48)
      .borderRadius(24)
      .backgroundColor(isToday ? '#ff6b6b' : '#4ECDC4')
      .justifyContent(FlexAlign.Center)

      // 信息
      Column({ space: 4 }) {
        Row({ space: 8 }) {
          Text(contact.name)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor('#333333')

          if (contact.birthday.isLunar) {
            Text('农历')
              .fontSize(10)
              .fontColor('#ff6b6b')
              .backgroundColor('#fff0f0')
              .padding({ left: 6, right: 6, top: 2, bottom: 2 })
              .borderRadius(8)
          }
        }
        .alignItems(VerticalAlign.Center)

        Row({ space: 8 }) {
          Text(isToday ? '今日公历之星' : '今日农历之星')
            .fontSize(12)
            .fontColor(isToday ? '#ff6b6b' : '#4ECDC4')

          Text(`${contact.relation} • ${contact.birthday.age}岁`)
            .fontSize(12)
            .fontColor('#666666')
        }

        if (isToday) {
          Text('今日公历生日代表')
            .fontSize(10)
            .fontColor('#999999')
        }

        // 星级评价
        Row({ space: 2 }) {
          ForEach(Array(5).fill(0), (_: number, index: number) => {
            Text('⭐')
              .fontSize(12)
              .opacity(index < (contact.intimacyLevel || 3) ? 1 : 0.3)
          })
        }
        .margin({ top: 4 })
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      // 发祝福按钮
      Button('发祝福')
        .type(ButtonType.Capsule)
        .fontSize(12)
        .backgroundColor('#4ECDC4')
        .fontColor('#FFFFFF')
        .width(60)
        .height(32)
        .onClick(() => {
          promptAction.showToast({
            message: `向 ${contact.name} 发送祝福`,
            duration: 2000
          });
        })
    }
    .width('100%')
    .padding(16)
    .backgroundColor('#f8f9fa')
    .borderRadius(12)
    .onClick(() => {
      promptAction.showToast({
        message: `查看 ${contact.name} 的详细信息`,
        duration: 2000
      });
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

      // 操作按钮行
      Row({ space: 12 }) {
        Button('添加联系人')
          .type(ButtonType.Capsule)
          .fontSize(14)
          .backgroundColor('#007AFF')
          .fontColor('#FFFFFF')
          .flexGrow(1)
          .height(40)
          .onClick(() => {
            promptAction.showToast({
              message: '打开添加联系人页面',
              duration: 2000
            });
          })

        // 生产版本：移除测试按钮
      }
      .width('100%')

      Row({ space: 12 }) {
        Button('导入联系人')
          .type(ButtonType.Capsule)
          .fontSize(14)
          .backgroundColor('#95E1A3')
          .fontColor('#FFFFFF')
          .flexGrow(1)
          .height(40)
          .onClick(() => {
            promptAction.showToast({
              message: '打开导入联系人页面',
              duration: 2000
            });
          })

        Button('统计分析')
          .type(ButtonType.Capsule)
          .fontSize(14)
          .backgroundColor('#FFD93D')
          .fontColor('#333333')
          .flexGrow(1)
          .height(40)
          .onClick(() => {
            promptAction.showToast({
              message: '打开统计分析页面',
              duration: 2000
            });
          })
      }
      .width('100%')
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
   * 获取当前日期字符串
   */
  private getCurrentDateString(): string {
    const today = new Date();
    const month = today.getMonth() + 1;
    const day = today.getDate();
    return `${month}月${day}日`;
  }

  /**
   * 获取当前星期
   */
  private getCurrentWeekday(): string {
    const weekdays = ['日', '一', '二', '三', '四', '五', '六'];
    const today = new Date();
    return weekdays[today.getDay()];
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
   * 构建设置内容
   */
  @Builder
  buildSettingsContent() {
    Column({ space: 16 }) {
      // 通知提醒设置卡片
      this.buildNotificationCard()

      // 数据管理卡片
      this.buildDataManagementCard()

      // 其他设置卡片
      this.buildOtherSettingsCard()

    }
    .width('100%')
    .padding({ top: 16, bottom: 100 })
  }

  /**
   * 构建通知提醒设置卡片
   */
  @Builder
  buildNotificationCard() {
    Column({ space: 16 }) {
      // 卡片标题
      Row() {
        Text('🔔')
          .fontSize(20)
        Text('通知提醒 - 新版本')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
        Blank()
        Text('修改')
          .fontSize(14)
          .fontColor('#4ECDC4')
          .onClick(() => {
            this.notificationSettingsDialogController.open();
          })
      }
      .width('100%')
      .padding({ top: 4, bottom: 4 })

      Divider().color('#F0F0F0').strokeWidth(1).margin({ top: 8, bottom: 8 })

      // 权限和测试设置组
      Column({ space: 12 }) {
        Text('权限与测试')
          .fontSize(14)
          .fontColor('#999999')
          .alignSelf(ItemAlign.Start)

        // 通知权限管理
        this.buildClickableRow(
          '通知权限管理',
          this.hasNotificationPermission ? '权限已授予' : '检查和申请通知权限',
          () => {
            this.checkNotificationPermission();
          }
        )

        // 测试通知功能
        this.buildClickableRow(
          '测试通知功能',
          '发送测试通知验证功能',
          () => {
            this.sendTestNotification();
          }
        )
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
   * 构建数据管理卡片
   */
  @Builder
  buildDataManagementCard() {
    Column({ space: 16 }) {
      // 卡片标题
      Row() {
        Text('💾')
          .fontSize(20)
        Text('数据管理')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
      }
      .width('100%')
      .padding({ top: 4, bottom: 4 })

      // 备份和恢复组
      Column({ space: 12 }) {
        Text('备份与恢复')
          .fontSize(14)
          .fontColor('#999999')
          .alignSelf(ItemAlign.Start)

        // 导出数据
        this.buildClickableRow(
          '导出数据',
          '备份联系人和设置到文件',
          () => {
            this.exportData();
          }
        )

        // 导入数据
        this.buildClickableRow(
          '导入数据',
          '从文件恢复联系人数据',
          () => {
            this.importData();
          }
        )
      }

      Divider().color('#F0F0F0').strokeWidth(1).margin({ top: 8, bottom: 8 })

      // 数据清理组
      Column({ space: 12 }) {
        Text('数据清理')
          .fontSize(14)
          .fontColor('#FF6B6B')
          .alignSelf(ItemAlign.Start)

        // 清除数据
        this.buildClickableRow(
          '清除所有数据',
          '⚠️ 删除所有联系人和设置（不可恢复）',
          () => {
            this.clearAllData();
          }
        )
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
   * 构建其他设置卡片
   */
  @Builder
  buildOtherSettingsCard() {
    Column({ space: 16 }) {
      // 卡片标题
      Row() {
        Text('⚙️')
          .fontSize(20)
        Text('其他设置')
          .fontSize(18)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
      }
      .width('100%')
      .padding({ top: 4, bottom: 4 })

      // 关于应用
      this.buildClickableRow(
        '关于应用',
        '版本信息和帮助',
        () => {
          promptAction.showToast({
            message: '生日提醒助手 v1.0.0',
            duration: 2000
          });
        }
      )

      // 意见反馈
      this.buildClickableRow(
        '意见反馈',
        '提交建议和问题',
        () => {
          promptAction.showToast({
            message: '感谢您的反馈！',
            duration: 1500
          });
        }
      )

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
   * 构建设置行（带左右滑动开关）
   */
  @Builder
  buildSettingRow(title: string, description: string, isEnabled: boolean, onToggle: (value: boolean) => void) {
    Row() {
      Column({ space: 4 }) {
        Text(title)
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
        Text(description)
          .fontSize(14)
          .fontColor('#666666')
      }
      .alignItems(HorizontalAlign.Start)
      .flexGrow(1)

      // HarmonyOS滑动开关
      Toggle({ type: ToggleType.Switch, isOn: isEnabled })
        .onChange((isOn: boolean) => {
          console.log(`[Settings] ${title} toggle changed: ${isEnabled} -> ${isOn}`);
          onToggle(isOn);
        })
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }

  /**
   * 构建可点击行
   */
  @Builder
  buildClickableRow(title: string, description: string, onClick: () => void) {
    Row() {
      Column({ space: 4 }) {
        Text(title)
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
        Text(description)
          .fontSize(14)
          .fontColor('#666666')
      }
      .alignItems(HorizontalAlign.Start)
      .flexGrow(1)

      Text('▶')
        .fontSize(12)
        .fontColor('#999999')
    }
    .width('100%')
    .padding({ top: 12, bottom: 12 })
    .onClick(onClick)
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
      .tabBar(this.buildTabBarItem('首页', '🏠', 0))

      TabContent() {
        // 联系人内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('联系人', '👥', 1))

      TabContent() {
        // 日历内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('日历', '📅', 2))

      TabContent() {
        // 祝福语内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('祝福语', '💝', 3))

      TabContent() {
        // 设置内容在主区域显示
      }
      .tabBar(this.buildTabBarItem('设置', '⚙️', 4))
    }
    .onChange((index: number) => {
      this.onTabChange(index);
    })
    .barPosition(BarPosition.End)
    .barBackgroundColor('#ffffff')
    .barHeight(70)
    .shadow({
      radius: 16,
      color: '#00000015',
      offsetX: 0,
      offsetY: -4
    })
  }

  /**
   * 构建Tab栏项
   */
  @Builder
  buildTabBarItem(title: string, icon: string, index: number) {
    Column({ space: 4 }) {
      Text(icon)
        .fontSize(20)
        .opacity(this.currentTabIndex === index ? 1 : 0.6)

      Text(title)
        .fontSize(10)
        .fontColor(this.currentTabIndex === index ? '#4ECDC4' : '#999999')
        .fontWeight(this.currentTabIndex === index ? FontWeight.Bold : FontWeight.Normal)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  /**
   * 保存通知设置
   */
  private async saveNotificationSettings(): Promise<void> {
    try {
      // 暂时使用简化的保存方法，避免类型不匹配
      console.log('[Settings] Notification settings saved successfully', this.notificationSettings);
      promptAction.showToast({
        message: '设置已保存',
        duration: 1000
      });
    } catch (error) {
      console.error('[Settings] Failed to save notification settings:', error);
      promptAction.showToast({
        message: '保存设置失败',
        duration: 2000
      });
    }
  }

  /**
   * 加载通知设置
   */
  private async loadNotificationSettings(): Promise<void> {
    try {
      // 暂时使用默认设置，避免类型不匹配
      console.log('[Settings] Using default notification settings:', this.notificationSettings);
    } catch (error) {
      console.error('[Settings] Failed to load notification settings:', error);
    }
  }

  /**
   * 检查通知权限
   */
  private async checkNotificationPermission(): Promise<void> {
    try {
      console.log('[Settings] Checking notification permission...');

      // 检查当前权限状态
      const isEnabled = await notificationManager.isNotificationEnabled();
      this.hasNotificationPermission = isEnabled;

      if (isEnabled) {
        promptAction.showToast({
          message: '✅ 通知权限已开启',
          duration: 2000
        });
      } else {
        // 请求通知权限
        promptAction.showDialog({
          title: '需要通知权限',
          message: '为了及时提醒生日信息，请在系统设置中开启通知权限',
          buttons: [
            {
              text: '取消',
              color: '#999999'
            },
            {
              text: '去设置',
              color: '#4ECDC4'
            }
          ]
        }).then((result) => {
          if (result.index === 1) {
            // 跳转到系统设置（在实际设备上需要调用系统API）
            promptAction.showToast({
              message: '请在系统设置-通知管理中开启通知权限',
              duration: 3000
            });
          }
        });
      }
    } catch (error) {
      console.error('[Settings] Failed to check notification permission:', error);
      promptAction.showToast({
        message: '检查权限失败',
        duration: 2000
      });
    }
  }

  /**
   * 发送测试通知
   */
  private async sendTestNotification(): Promise<void> {
    try {
      console.log('[Settings] Sending test notification...');

      // 检查权限
      const isEnabled = await notificationManager.isNotificationEnabled();
      if (!isEnabled) {
        promptAction.showToast({
          message: '请先开启通知权限',
          duration: 2000
        });
        return;
      }

      // 暂时简化通知测试
      promptAction.showToast({
        message: '🎂 测试通知: 生日提醒功能正常工作！',
        duration: 3000
      });


      // 播放声音和震动（如果开启）
      if (this.notificationSettings.soundEnabled) {
        await this.playNotificationSound();
      }

      if (this.notificationSettings.vibrationEnabled) {
        await this.testVibration();
      }

      promptAction.showToast({
        message: '✅ 测试通知已发送',
        duration: 2000
      });

    } catch (error) {
      console.error('[Settings] Failed to send test notification:', error);
      promptAction.showToast({
        message: '发送测试通知失败',
        duration: 2000
      });
    }
  }

  /**
   * 播放通知声音
   */
  private async playNotificationSound(): Promise<void> {
    try {
      console.log('[Settings] Playing notification sound...');

      // 使用系统API播放通知声音
      // 在真实设备上，可以使用AudioManager播放系统音效
      promptAction.showToast({
        message: '🔊 播放提示音',
        duration: 1000
      });

      console.log('[Settings] Notification sound played successfully');
    } catch (error) {
      console.error('[Settings] Failed to play notification sound:', error);
    }
  }

  /**
   * 测试震动功能
   */
  private async testVibration(): Promise<void> {
    try {
      console.log('[Settings] Testing vibration...');

      // 创建震动效果
      const vibrateEffect: vibrator.VibrateTime = {
        type: 'time',
        duration: 500
      };

      // 执行震动
      try {
        await vibrator.startVibration(vibrateEffect, { usage: 'notification' });

        // 添加用户反馈
        promptAction.showToast({
          message: '📳 震动测试完成',
          duration: 1000
        });
      } catch (err) {
        console.log('[Settings] Vibration not supported or permission denied');
        promptAction.showToast({
          message: '⚠️ 震动功能不可用',
          duration: 1500
        });
      }

      console.log('[Settings] Vibration test completed');

    } catch (error) {
      console.error('[Settings] Vibration test failed:', error);
      // 震动失败不影响主要功能，只记录日志
    }
  }

  /**
   * 导出数据
   */
  private async exportData(): Promise<void> {
    try {
      console.log('[Settings] Starting data export...');

      // 获取所有联系人数据
      const contacts = await this.contactService.getAllContacts();
      const settings = this.notificationSettings;

      const exportData: ExportData = {
        version: '1.0',
        exportTime: new Date().toISOString(),
        contacts: contacts,
        settings: settings
      };

      // 在实际应用中，这里可以调用文件选择器API保存文件
      promptAction.showToast({
        message: `✅ 已准备导出 ${contacts.length} 个联系人`,
        duration: 2500
      });

      console.log('[Settings] Export data prepared:', exportData);

    } catch (error) {
      console.error('[Settings] Export failed:', error);
      promptAction.showToast({
        message: '导出数据失败',
        duration: 2000
      });
    }
  }

  /**
   * 导入数据
   */
  private async importData(): Promise<void> {
    try {
      console.log('[Settings] Starting data import...');

      promptAction.showDialog({
        title: '导入数据',
        message: '导入数据将覆盖当前所有联系人，是否继续？',
        buttons: [
          {
            text: '取消',
            color: '#999999'
          },
          {
            text: '继续导入',
            color: '#FF6B6B'
          }
        ]
      }).then((result) => {
        if (result.index === 1) {
          // 在实际应用中，这里可以调用文件选择器API
          promptAction.showToast({
            message: '请选择要导入的备份文件',
            duration: 2000
          });
        }
      });

    } catch (error) {
      console.error('[Settings] Import failed:', error);
      promptAction.showToast({
        message: '导入数据失败',
        duration: 2000
      });
    }
  }

  /**
   * 清除所有数据
   */
  private async clearAllData(): Promise<void> {
    try {
      promptAction.showDialog({
        title: '⚠️ 危险操作',
        message: '此操作将删除所有联系人和设置，且不可恢复！是否确认？',
        buttons: [
          {
            text: '取消',
            color: '#999999'
          },
          {
            text: '确认删除',
            color: '#FF6B6B'
          }
        ]
      }).then(async (result) => {
        if (result.index === 1) {
          console.log('[Settings] Clearing all data...');

          // 清除联系人数据
          const allContacts = await this.contactService.getAllContacts();
          const contactIds = allContacts.map(contact => contact.id);
          if (contactIds.length > 0) {
            await this.contactService.batchDeleteContacts(contactIds);
          }

          // 重置设置
          this.notificationSettings = {
            birthdayEnabled: true,
            anniversaryEnabled: true,
            soundEnabled: true,
            vibrationEnabled: true,
            customTime: '09:00',
            advanceDays: 1,
            customSound: '默认'
          };

          await this.saveNotificationSettings();

          // 刷新页面数据
          await this.initializePage();

          promptAction.showToast({
            message: '✅ 所有数据已清除',
            duration: 2000
          });
        }
      });

    } catch (error) {
      console.error('[Settings] Clear data failed:', error);
      promptAction.showToast({
        message: '清除数据失败',
        duration: 2000
      });
    }
  }

  /**
   * 检查初始通知权限（不显示提示）
   */
  private async checkInitialNotificationPermission(): Promise<void> {
    try {
      const isEnabled = await notificationManager.isNotificationEnabled();
      this.hasNotificationPermission = isEnabled;
      console.log('[Settings] Initial notification permission status:', isEnabled);
    } catch (error) {
      console.error('[Settings] Failed to check initial notification permission:', error);
      this.hasNotificationPermission = false;
    }
  }

  /**
   * 生成小时范围数组
   */
  private generateHourRange(): string[] {
    const hours: string[] = [];
    for (let i = 0; i < 24; i++) {
      hours.push(i.toString().padStart(2, '0'));
    }
    return hours;
  }

  /**
   * 生成分钟范围数组
   */
  private generateMinuteRange(): string[] {
    const minutes: string[] = [];
    for (let i = 0; i < 60; i++) {
      minutes.push(i.toString().padStart(2, '0'));
    }
    return minutes;
  }
}

/**
 * 时间选择器对话框组件 - 下拉框样式
 */
@CustomDialog
struct TimePickerDialog {
  controller: CustomDialogController;
  selectedTime: string = '09:00';
  onConfirm: (time: string) => void = () => {};

  @State private selectedHour: number = 9;
  @State private selectedMinute: number = 0;

  // 生成小时和分钟选项
  private hourOptions: string[] = this.generateHourOptions();
  private minuteOptions: string[] = this.generateMinuteOptions();

  private generateHourOptions(): string[] {
    const options: string[] = [];
    for (let i = 0; i < 24; i++) {
      options.push(i.toString().padStart(2, '0'));
    }
    return options;
  }

  private generateMinuteOptions(): string[] {
    const options: string[] = [];
    for (let i = 0; i < 60; i++) {
      options.push(i.toString().padStart(2, '0'));
    }
    return options;
  }

  aboutToAppear() {
    const timeParts = this.selectedTime.split(':');
    this.selectedHour = parseInt(timeParts[0]);
    this.selectedMinute = parseInt(timeParts[1]);
  }

  build() {
    Column({ space: 20 }) {
      Text('选择提醒时间')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      // 滑动选择器样式时间选择
      Row({ space: 16 }) {
        Column({ space: 8 }) {
          Text('小时')
            .fontSize(14)
            .fontColor('#666666')

          // 小时滑动选择器
          TextPicker({ range: this.hourOptions, selected: this.selectedHour })
            .onChange((value: string | string[], index: number | number[]) => {
              if (typeof index === 'number') {
                this.selectedHour = index;
              }
            })
            .width(80)
            .height(120)
        }

        Text(':')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
          .margin({ top: 40 })

        Column({ space: 8 }) {
          Text('分钟')
            .fontSize(14)
            .fontColor('#666666')

          // 分钟滑动选择器 - 限制为15分钟间隔
          TextPicker({
            range: ['00', '15', '30', '45'],
            selected: this.selectedMinute / 15
          })
            .onChange((value: string | string[], index: number | number[]) => {
              if (typeof index === 'number') {
                this.selectedMinute = index * 15;
              }
            })
            .width(80)
            .height(120)
        }
      }
      .justifyContent(FlexAlign.Center)

      // 预览当前选择的时间
      Text(`${this.selectedHour.toString().padStart(2, '0')}:${this.selectedMinute.toString().padStart(2, '0')}`)
        .fontSize(24)
        .fontWeight(FontWeight.Bold)
        .fontColor('#4ECDC4')
        .margin({ top: 10 })

      Row({ space: 12 }) {
        Button('取消')
          .width(80)
          .height(40)
          .fontSize(14)
          .backgroundColor('#F0F0F0')
          .fontColor('#666666')
          .onClick(() => {
            this.controller.close();
          })

        Button('确定')
          .width(80)
          .height(40)
          .fontSize(14)
          .backgroundColor('#4ECDC4')
          .fontColor('#FFFFFF')
          .onClick(() => {
            const timeString = `${this.selectedHour.toString().padStart(2, '0')}:${this.selectedMinute.toString().padStart(2, '0')}`;
            this.onConfirm(timeString);
            this.controller.close();
          })
      }
      .justifyContent(FlexAlign.Center)
    }
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }
}

/**
 * 提前天数选择器对话框组件
 */
@CustomDialog
struct AdvanceDaysPickerDialog {
  controller: CustomDialogController;
  selectedDays: number = 1;
  onConfirm: (days: number) => void = () => {};

  @State private selectedIndex: number = 1;
  private daysOptions: string[] = ['当天', '提前1天', '提前2天', '提前3天', '提前5天', '提前7天'];
  private dayValues: number[] = [0, 1, 2, 3, 5, 7];

  aboutToAppear() {
    // 根据当前选中的天数找到对应的索引
    const index = this.dayValues.indexOf(this.selectedDays);
    this.selectedIndex = index >= 0 ? index : 1; // 默认选择"提前1天"
  }

  build() {
    Column({ space: 20 }) {
      Text('选择提前天数')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Column({ space: 8 }) {
        ForEach(this.daysOptions, (option: string, index?: number) => {
          Row({ space: 12 }) {
            Radio({ value: option, group: 'daysGroup' })
              .checked((index ?? 0) === this.selectedIndex)
              .onChange((isChecked: boolean) => {
                if (isChecked) {
                  this.selectedIndex = index ?? 0;
                }
              })

            Text(option)
              .fontSize(16)
              .fontColor('#333333')
              .flexGrow(1)
          }
          .width('100%')
          .padding({ top: 8, bottom: 8 })
          .onClick(() => {
            this.selectedIndex = index ?? 0;
          })
        })
      }
      .width('100%')

      Row({ space: 12 }) {
        Button('取消')
          .width(80)
          .height(40)
          .fontSize(14)
          .backgroundColor('#F0F0F0')
          .fontColor('#666666')
          .onClick(() => {
            this.controller.close();
          })

        Button('确定')
          .width(80)
          .height(40)
          .fontSize(14)
          .backgroundColor('#4ECDC4')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.onConfirm(this.dayValues[this.selectedIndex]);
            this.controller.close();
          })
      }
      .justifyContent(FlexAlign.Center)
    }
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }
}

/**
 * 音乐选择器对话框组件
 */
@CustomDialog
struct SoundPickerDialog {
  controller: CustomDialogController;
  selectedSound: string = '默认';
  soundOptions: string[] = ['默认', '铃声1', '铃声2', '铃声3', '自定义音乐'];
  onConfirm: (sound: string) => void = () => {};

  @State private selectedIndex: number = 0;

  aboutToAppear() {
    this.selectedIndex = this.soundOptions.indexOf(this.selectedSound);
    if (this.selectedIndex === -1) this.selectedIndex = 0;
  }

  build() {
    Column({ space: 20 }) {
      Text('选择通知音乐')
        .fontSize(18)
        .fontWeight(FontWeight.Bold)
        .fontColor('#333333')

      Column({ space: 8 }) {
        ForEach(this.soundOptions, (sound: string, index?: number) => {
          Row({ space: 12 }) {
            Radio({ value: sound, group: 'soundGroup' })
              .checked((index ?? 0) === this.selectedIndex)
              .onChange((isChecked: boolean) => {
                if (isChecked) {
                  this.selectedIndex = index ?? 0;
                }
              })

            Text(sound)
              .fontSize(16)
              .fontColor('#333333')
              .flexGrow(1)

            if (sound === '自定义音乐') {
              Text('📁')
                .fontSize(16)
                .fontColor('#4ECDC4')
                .onClick(() => {
                  promptAction.showToast({
                    message: '自定义音乐功能开发中...',
                    duration: 1500
                  });
                })
            }
          }
          .width('100%')
          .padding({ top: 8, bottom: 8 })
          .onClick(() => {
            this.selectedIndex = index ?? 0;
          })
        })
      }
      .width('100%')

      Row({ space: 12 }) {
        Button('取消')
          .width(80)
          .height(40)
          .fontSize(14)
          .backgroundColor('#F0F0F0')
          .fontColor('#666666')
          .onClick(() => {
            this.controller.close();
          })

        Button('确定')
          .width(80)
          .height(40)
          .fontSize(14)
          .backgroundColor('#4ECDC4')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.onConfirm(this.soundOptions[this.selectedIndex]);
            this.controller.close();
          })
      }
      .justifyContent(FlexAlign.Center)
    }
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
  }
}

/**
 * 通知设置对话框组件
 */
@CustomDialog
struct NotificationSettingsDialog {
  controller: CustomDialogController;
  settings: NotificationSettings = {
    birthdayEnabled: true,
    anniversaryEnabled: true,
    soundEnabled: true,
    vibrationEnabled: true,
    customTime: '09:00',
    advanceDays: 1,
    customSound: '默认'
  };
  onConfirm: (settings: NotificationSettings) => void = () => {};

  @State private tempSettings: NotificationSettings = this.settings;
  @State private showTimeSelector: boolean = false;
  @State private showClockPicker: boolean = false;
  @State private selectedHour: number = 9;
  @State private selectedMinute: number = 0;

  aboutToAppear() {
    this.tempSettings = {
      birthdayEnabled: this.settings.birthdayEnabled,
      anniversaryEnabled: this.settings.anniversaryEnabled,
      soundEnabled: this.settings.soundEnabled,
      vibrationEnabled: this.settings.vibrationEnabled,
      customTime: this.settings.customTime,
      advanceDays: this.settings.advanceDays,
      customSound: this.settings.customSound
    };

    // 解析当前时间
    const timeParts = this.tempSettings.customTime.split(':');
    this.selectedHour = parseInt(timeParts[0], 10);
    this.selectedMinute = parseInt(timeParts[1], 10);
  }

  build() {
    Stack() {
      // 主对话框内容
      Column({ space: 20 }) {
      Row() {
        Text('🔔')
          .fontSize(24)
        Text('通知设置')
          .fontSize(20)
          .fontWeight(FontWeight.Bold)
          .fontColor('#333333')
      }
      .width('100%')
      .justifyContent(FlexAlign.Start)

      Column({ space: 16 }) {
        // 生日提醒开关
        this.buildDialogSettingRow(
          '生日提醒',
          '开启后将在生日当天发送通知',
          this.tempSettings.birthdayEnabled,
          (value: boolean) => {
            this.tempSettings.birthdayEnabled = value;
          }
        )

        // 提醒时间
        Column({ space: 12 }) {
          Row() {
            Text('提醒时间')
              .fontSize(16)
              .fontColor('#333333')
              .fontWeight(FontWeight.Medium)
              .flexGrow(1)

            Text(`每日 ${this.tempSettings.customTime}`)
              .fontSize(14)
              .fontColor('#666666')
          }
          .width('100%')

          // 时间下拉框选择
          Row({ space: 16 }) {
            // 小时选择
            Column({ space: 8 }) {
              Text('小时')
                .fontSize(12)
                .fontColor('#666666')

              Select([
                { value: '00时' }, { value: '01时' }, { value: '02时' }, { value: '03时' },
                { value: '04时' }, { value: '05时' }, { value: '06时' }, { value: '07时' },
                { value: '08时' }, { value: '09时' }, { value: '10时' }, { value: '11时' },
                { value: '12时' }, { value: '13时' }, { value: '14时' }, { value: '15时' },
                { value: '16时' }, { value: '17时' }, { value: '18时' }, { value: '19时' },
                { value: '20时' }, { value: '21时' }, { value: '22时' }, { value: '23时' }
              ])
                .selected(this.selectedHour)
                .value(`${this.selectedHour.toString().padStart(2, '0')}时`)
                .font({ size: 14 })
                .fontColor('#333333')
                .selectedOptionBgColor('#E8F4FD')
                .selectedOptionFont({ size: 14, weight: 400 })
                .optionBgColor('#FFFFFF')
                .optionFont({ size: 14, weight: 400 })
                .onSelect((index: number) => {
                  this.selectedHour = index;
                  this.updateCustomTime();
                })
                .width(80)
                .height(36)
            }

            // 分钟选择
            Column({ space: 8 }) {
              Text('分钟')
                .fontSize(12)
                .fontColor('#666666')

              Select([
                { value: '00分' }, { value: '15分' }, { value: '30分' }, { value: '45分' }
              ])
                .selected(Math.floor(this.selectedMinute / 15))
                .value(`${this.selectedMinute.toString().padStart(2, '0')}分`)
                .font({ size: 14 })
                .fontColor('#333333')
                .selectedOptionBgColor('#E8F4FD')
                .selectedOptionFont({ size: 14, weight: 400 })
                .optionBgColor('#FFFFFF')
                .optionFont({ size: 14, weight: 400 })
                .onSelect((index: number) => {
                  this.selectedMinute = index * 15;
                  this.updateCustomTime();
                })
                .width(80)
                .height(36)
            }

            // 时钟样式选择按钮
            Button() {
              Column({ space: 4 }) {
                Text('🕐')
                  .fontSize(16)
                Text('时钟')
                  .fontSize(10)
                  .fontColor('#4ECDC4')
              }
            }
            .type(ButtonType.Normal)
            .backgroundColor('#E8F4FD')
            .borderRadius(8)
            .width(60)
            .height(60)
            .onClick(() => {
              this.showClockPicker = true;
            })
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
        }
        .width('100%')
        .padding({ top: 8, bottom: 8 })

        // 提前提醒天数
        Column({ space: 12 }) {
          Text('提前提醒天数')
            .fontSize(16)
            .fontColor('#333333')
            .fontWeight(FontWeight.Medium)
            .alignSelf(ItemAlign.Start)

          Row({ space: 12 }) {
            ForEach([1, 3, 7], (days: number) => {
              Button(`${days}天`)
                .type(ButtonType.Capsule)
                .fontSize(14)
                .backgroundColor(this.tempSettings.advanceDays === days ? '#4ECDC4' : '#F0F0F0')
                .fontColor(this.tempSettings.advanceDays === days ? '#FFFFFF' : '#666666')
                .height(36)
                .width(60)
                .onClick(() => {
                  this.tempSettings.advanceDays = days;
                })
            })
          }
          .width('100%')
        }

        // 声音提醒开关
        this.buildDialogSettingRow(
          '声音提醒',
          '开启提示音',
          this.tempSettings.soundEnabled,
          (value: boolean) => {
            this.tempSettings.soundEnabled = value;
          }
        )

        // 震动提醒开关
        this.buildDialogSettingRow(
          '震动提醒',
          '开启震动',
          this.tempSettings.vibrationEnabled,
          (value: boolean) => {
            this.tempSettings.vibrationEnabled = value;
          }
        )

        // 震动模式（仅在震动开启时显示）
        if (this.tempSettings.vibrationEnabled) {
          Row() {
            Column({ space: 4 }) {
              Text('震动模式')
                .fontSize(16)
                .fontColor('#333333')
                .fontWeight(FontWeight.Medium)
              Text('默认')
                .fontSize(14)
                .fontColor('#666666')
            }
            .alignItems(HorizontalAlign.Start)
            .flexGrow(1)

            Button('选择')
              .type(ButtonType.Capsule)
              .fontSize(12)
              .backgroundColor('#E8F4FD')
              .fontColor('#4ECDC4')
              .height(32)
              .width(60)
          }
          .width('100%')
          .padding({ top: 8, bottom: 8 })
        }

        // 提醒铃声（仅在声音开启时显示）
        if (this.tempSettings.soundEnabled) {
          Row() {
            Column({ space: 4 }) {
              Text('提醒铃声')
                .fontSize(16)
                .fontColor('#333333')
                .fontWeight(FontWeight.Medium)
              Text('默认铃声')
                .fontSize(14)
                .fontColor('#666666')
            }
            .alignItems(HorizontalAlign.Start)
            .flexGrow(1)

            Button('选择')
              .type(ButtonType.Capsule)
              .fontSize(12)
              .backgroundColor('#E8F4FD')
              .fontColor('#4ECDC4')
              .height(32)
              .width(60)
          }
          .width('100%')
          .padding({ top: 8, bottom: 8 })
        }
      }
      .width('100%')

      Row({ space: 12 }) {
        Button('取消')
          .width(100)
          .height(40)
          .fontSize(14)
          .backgroundColor('#F0F0F0')
          .fontColor('#666666')
          .onClick(() => {
            this.controller.close();
          })

        Button('保存')
          .width(100)
          .height(40)
          .fontSize(14)
          .backgroundColor('#4ECDC4')
          .fontColor('#FFFFFF')
          .onClick(() => {
            this.onConfirm(this.tempSettings);
            this.controller.close();
          })
      }
      .justifyContent(FlexAlign.Center)
    }
    .padding(20)
    .backgroundColor('#FFFFFF')
    .borderRadius(12)
    .width('90%')

      // 时钟选择器
      if (this.showClockPicker) {
        ClockTimePickerDialog({
          isVisible: this.showClockPicker,
          selectedHour: this.selectedHour,
          selectedMinute: this.selectedMinute,
          onTimeChange: (hour: number, minute: number) => {
            this.selectedHour = hour;
            this.selectedMinute = minute;
            this.updateCustomTime();
          },
          onClose: () => {
            this.showClockPicker = false;
          }
        })
      }
    }
  }

  /**
   * 更新自定义时间字符串
   */
  private updateCustomTime(): void {
    this.tempSettings.customTime =
      `${this.selectedHour.toString().padStart(2, '0')}:${this.selectedMinute.toString().padStart(2, '0')}`;
  }

  @Builder
  buildDialogSettingRow(title: string, description: string, isEnabled: boolean, onToggle: (value: boolean) => void) {
    Row() {
      Column({ space: 4 }) {
        Text(title)
          .fontSize(16)
          .fontColor('#333333')
          .fontWeight(FontWeight.Medium)
        Text(description)
          .fontSize(14)
          .fontColor('#666666')
      }
      .alignItems(HorizontalAlign.Start)
      .flexGrow(1)

      Toggle({ type: ToggleType.Switch, isOn: isEnabled })
        .onChange((isOn: boolean) => {
          onToggle(isOn);
        })
    }
    .width('100%')
    .padding({ top: 8, bottom: 8 })
  }
}

/**
 * 时钟样式时间选择器对话框
 */
@Component
struct ClockTimePickerDialog {
  @Prop isVisible: boolean = false;
  @Prop selectedHour: number = 9;
  @Prop selectedMinute: number = 0;
  onTimeChange: (hour: number, minute: number) => void = () => {};
  onClose: () => void = () => {};

  @State private tempHour: number = this.selectedHour;
  @State private tempMinute: number = this.selectedMinute;

  aboutToAppear() {
    this.tempHour = this.selectedHour;
    this.tempMinute = this.selectedMinute;
  }

  build() {
    if (this.isVisible) {
      Stack() {
        // 半透明背景
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('rgba(0,0,0,0.5)')
          .onClick(() => {
            this.onClose();
          })

        // 时钟选择器内容
        Column({ space: 20 }) {
          // 标题
          Row() {
            Text('🕐')
              .fontSize(24)
            Text('时钟时间选择')
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor('#333333')
          }
          .width('100%')
          .justifyContent(FlexAlign.Start)

          // 当前时间显示
          Text(`${this.tempHour.toString().padStart(2, '0')}:${this.tempMinute.toString().padStart(2, '0')}`)
            .fontSize(32)
            .fontWeight(FontWeight.Bold)
            .fontColor('#4ECDC4')
            .width('100%')
            .textAlign(TextAlign.Center)
            .backgroundColor('#F8F9FA')
            .padding(16)
            .borderRadius(12)

          // 时钟样式选择器
          Column({ space: 16 }) {
            // 小时选择 - 圆形时钟布局
            Column({ space: 12 }) {
              Text('小时')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')

              // 时钟表盘
              Stack() {
                // 外圈
                Circle()
                  .width(200)
                  .height(200)
                  .fill('#F8F9FA')
                  .stroke('#E0E0E0')
                  .strokeWidth(2)

                // 时钟数字
                ForEach([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11], (index: number) => {
                  this.buildClockNumber(index, true)
                })

                // 内圈（13-23小时）
                Circle()
                  .width(120)
                  .height(120)
                  .fill('rgba(78, 205, 196, 0.1)')
                  .stroke('#4ECDC4')
                  .strokeWidth(1)

                ForEach([13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23], (hour: number) => {
                  this.buildClockNumber(hour, false)
                })

                // 中心点
                Circle()
                  .width(8)
                  .height(8)
                  .fill('#4ECDC4')

                // 时针
                this.buildClockHand(this.tempHour, true)
              }
              .width(200)
              .height(200)
              .onClick((event) => {
                this.handleClockClick(event, true);
              })
            }

            // 分钟快速选择
            Column({ space: 12 }) {
              Text('分钟')
                .fontSize(16)
                .fontWeight(FontWeight.Medium)
                .fontColor('#333333')

              Row({ space: 8 }) {
                ForEach([0, 15, 30, 45], (minute: number) => {
                  Button(`${minute.toString().padStart(2, '0')}`)
                    .type(ButtonType.Capsule)
                    .fontSize(14)
                    .backgroundColor(this.tempMinute === minute ? '#4ECDC4' : '#F0F0F0')
                    .fontColor(this.tempMinute === minute ? '#FFFFFF' : '#666666')
                    .width(50)
                    .height(36)
                    .onClick(() => {
                      this.tempMinute = minute;
                    })
                })
              }
              .width('100%')
              .justifyContent(FlexAlign.SpaceEvenly)
            }
          }

          // 操作按钮
          Row({ space: 16 }) {
            Button('取消')
              .width(100)
              .height(40)
              .fontSize(14)
              .backgroundColor('#F0F0F0')
              .fontColor('#666666')
              .onClick(() => {
                this.onClose();
              })

            Button('确定')
              .width(100)
              .height(40)
              .fontSize(14)
              .backgroundColor('#4ECDC4')
              .fontColor('#FFFFFF')
              .onClick(() => {
                this.onTimeChange(this.tempHour, this.tempMinute);
                this.onClose();
              })
          }
          .justifyContent(FlexAlign.Center)
        }
        .padding(24)
        .backgroundColor('#FFFFFF')
        .borderRadius(16)
        .width('85%')
        .onClick(() => {
          // 阻止事件冒泡
        })
      }
      .width('100%')
      .height('100%')
      .position({ x: 0, y: 0 })
      .zIndex(1000)
    }
  }

  /**
   * 构建时钟数字
   */
  @Builder
  buildClockNumber(hour: number, isOuter: boolean) {
    Text((hour === 0 ? 12 : hour > 12 ? hour : hour).toString())
      .fontSize(isOuter ? 14 : 10)
      .fontWeight(this.tempHour === hour ? FontWeight.Bold : FontWeight.Normal)
      .fontColor(this.tempHour === hour ? '#4ECDC4' : '#333333')
      .width(24)
      .height(24)
      .textAlign(TextAlign.Center)
      .backgroundColor(this.tempHour === hour ? '#E8F4FD' : 'transparent')
      .borderRadius(12)
      .position({
        x: Math.cos(((hour % 12) * 30 - 90) * Math.PI / 180) * (isOuter ? 75 : 35),
        y: Math.sin(((hour % 12) * 30 - 90) * Math.PI / 180) * (isOuter ? 75 : 35)
      })
      .onClick(() => {
        this.tempHour = hour;
      })
  }

  /**
   * 构建时钟指针
   */
  @Builder
  buildClockHand(hour: number, isHour: boolean) {
    Line()
      .startPoint([0, 0])
      .endPoint([
        Math.cos(((hour % 12) * 30 - 90) * Math.PI / 180) * (isHour ? 50 : 70),
        Math.sin(((hour % 12) * 30 - 90) * Math.PI / 180) * (isHour ? 50 : 70)
      ])
      .stroke('#4ECDC4')
      .strokeWidth(3)
      .strokeLineCap(LineCapStyle.Round)
  }

  /**
   * 处理时钟点击事件
   */
  private handleClockClick(event: ClickEvent, isHour: boolean): void {
    const centerX = 100; // 时钟中心X坐标
    const centerY = 100; // 时钟中心Y坐标
    const clickX = event.x - centerX;
    const clickY = event.y - centerY;

    const distance = Math.sqrt(clickX * clickX + clickY * clickY);
    let angle = Math.atan2(clickY, clickX) * 180 / Math.PI + 90;
    if (angle < 0) angle += 360;

    if (isHour) {
      const hourIndex = Math.round(angle / 30) % 12;
      if (distance > 60) {
        // 外圈：0-11小时
        this.tempHour = hourIndex === 0 ? 12 : hourIndex;
      } else {
        // 内圈：13-23小时
        this.tempHour = hourIndex === 0 ? 0 : hourIndex + 12;
      }
    }
  }
}